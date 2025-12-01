#' Convert Paralysis Assay Data to WPA Format
#'
#' @param input_file Path to the paralysis assay CSV file
#' @param output_dir Directory to save the converted files (default: same as input file)
#' @param worm_strain Optional: Worm strain to add to metadata
#' @param bacteria Optional: Bacteria to add to metadata
#' @return Writes converted CSV files to output directory
#' @export WPA_convert
#'
#' @import readr
#' 
#' This function was written to convert paralysis assay data to WPA format for plotting
#' 
WPA_convert <- function(input_file, 
                        output_dir = dirname(input_file),
                        worm_strain = "",
                        bacteria = "") {
  
  # Read the input file
  cat("Reading input file:", input_file, "\n")
  raw_data <- read.csv(input_file, header = FALSE, stringsAsFactors = FALSE)
  
  # Extract metadata from first rows
  shift_datetime <- raw_data[1, 2]  # DATE AND TIME OF SHIFT
  cat("Shift datetime:", shift_datetime, "\n")
  
  # Extract hours from row 2 (Hours Since Shift)
  hours_row <- raw_data[2, ]
  time_points <- c()
  time_block_starts <- c()  # Starting column for each time block
  
  # Find all time point columns - they mark the start of each data block
  for (i in 2:ncol(hours_row)) {
    if (!is.na(hours_row[i]) && grepl("hours", hours_row[i], ignore.case = TRUE)) {
      hour_value <- as.numeric(gsub(" hours", "", as.character(hours_row[i])))
      # Exclude invalid time points (0, negative, or NA values)
      if (!is.na(hour_value) && hour_value > 0) {
        time_points <- c(time_points, hour_value)
        time_block_starts <- c(time_block_starts, i)
      }
    }
  }
  
  cat("Found", length(time_points), "time points:", paste(time_points, collapse = ", "), "\n")
  
  # Get all conditions and their data
  # Data starts at row 5
  data_start_row <- 5
  all_data <- raw_data[data_start_row:nrow(raw_data), ]
  
  # Find all unique conditions from the first time block
  # In the first time block, Condition is in column 2
  first_block_condition_col <- 2
  conditions <- unique(all_data[, first_block_condition_col])
  conditions <- conditions[conditions != "" & !is.na(conditions)]
  cat("Found conditions:", paste(conditions, collapse = ", "), "\n")
  
  # Process each condition separately
  for (condition in conditions) {
    cat("\nProcessing condition:", condition, "\n")
    
    # Get all plates for this condition
    plates_list <- list()
    
    # Extract data for each time point
    # Each time block has 9 columns: Condition, Plate-Number, Total-Worms, Non-Paralyzed, New-Paralyzed, Total-Paralyzed, Crawled-Off, Other, Offspring-Count
    for (t_idx in 1:length(time_points)) {
      block_start <- time_block_starts[t_idx]
      
      # Column offsets within each block
      # In row 2, "XX hours" appears at block_start
      # In row 4 and data rows, that same column has "Condition"
      condition_col <- block_start          # Condition is at the hour marker column
      plate_col <- block_start + 1          # Plate-Number is 1 column after
      non_paralyzed_col <- block_start + 3  # Non-Paralyzed is 3 columns after
      new_paralyzed_col <- block_start + 4  # New-Paralyzed is 4 columns after
      crawled_off_col <- block_start + 6    # Crawled-Off is 6 columns after
      
      # Get rows for this condition
      for (row_idx in 1:nrow(all_data)) {
        cond <- all_data[row_idx, condition_col]
        if (!is.na(cond) && cond == condition) {
          plate_num <- all_data[row_idx, plate_col]
          if (!is.na(plate_num) && plate_num != "" && plate_num != "Plate-Number") {
            # Get values
            non_paralyzed <- all_data[row_idx, non_paralyzed_col]
            new_paralyzed <- all_data[row_idx, new_paralyzed_col]
            crawled_off <- all_data[row_idx, crawled_off_col]
            
            # Convert to numeric, treating empty or NA as 0
            non_paralyzed <- suppressWarnings(as.numeric(non_paralyzed))
            new_paralyzed <- suppressWarnings(as.numeric(new_paralyzed))
            crawled_off <- suppressWarnings(as.numeric(crawled_off))
            
            non_paralyzed <- ifelse(is.na(non_paralyzed), 0, non_paralyzed)
            new_paralyzed <- ifelse(is.na(new_paralyzed), 0, new_paralyzed)
            crawled_off <- ifelse(is.na(crawled_off), 0, crawled_off)
            
            # Store in plates list
            plate_key <- as.character(plate_num)
            if (!plate_key %in% names(plates_list)) {
              plates_list[[plate_key]] <- list(
                "Non-paralyzed" = rep(0, length(time_points)),
                "Paralyzed" = rep(0, length(time_points)),
                "Missing-Crawl-off" = rep(0, length(time_points))
              )
            }
            
            plates_list[[plate_key]][["Non-paralyzed"]][t_idx] <- non_paralyzed
            plates_list[[plate_key]][["Paralyzed"]][t_idx] <- new_paralyzed
            plates_list[[plate_key]][["Missing-Crawl-off"]][t_idx] <- crawled_off
          }
        }
      }
    }
    
    # Create output data frame in WLSplot format
    output_data <- data.frame(matrix(ncol = length(time_points) + 2, nrow = 0))
    colnames(output_data) <- c("Plate", "Hour", as.character(time_points))
    
    # Convert plates_list to output format
    for (plate_num in names(plates_list)) {
      for (event_type in c("Non-paralyzed", "Paralyzed", "Missing-Crawl-off")) {
        row_data <- c(plate_num, event_type, plates_list[[plate_num]][[event_type]])
        output_data <- rbind(output_data, row_data, stringsAsFactors = FALSE)
      }
    }
    
    colnames(output_data) <- c("Plate", "Hour", as.character(time_points))
    
    # Create full output with metadata
    metadata_rows <- data.frame(matrix("", ncol = ncol(output_data), nrow = 7))
    colnames(metadata_rows) <- colnames(output_data)
    
    # Row 1: Lifespan Number and Description
    metadata_rows[1, 1] <- "Lifespan Number"
    metadata_rows[1, 20] <- "Lifespan Description:"
    
    # Row 2: Worm Strain and Date Eggs Picked and Temp
    metadata_rows[2, 2] <- "Strain"
    metadata_rows[2, 3] <- worm_strain
    metadata_rows[2, 6] <- "Date Eggs Picked"
    metadata_rows[2, 13] <- "Temp"
    
    # Row 3: Bacteria and Date FUDR Added and Color
    metadata_rows[3, 2] <- "Bacteria"
    metadata_rows[3, 3] <- bacteria
    metadata_rows[3, 6] <- "Date FUDR Added"
    metadata_rows[3, 7] <- shift_datetime
    metadata_rows[3, 13] <- "Color"
    
    # Row 4: Treatment
    metadata_rows[4, 2] <- "Treatment"
    metadata_rows[4, 3] <- condition
    
    # Row 5: Date
    metadata_rows[5, 2] <- "Date"
    
    # Row 6: Initials
    metadata_rows[6, 2] <- "Initials"
    
    # Row 7 is the header row (will be replaced by output_data header)
    
    # Combine metadata and data
    final_output <- rbind(metadata_rows, output_data)
    
    # Create output filename
    input_basename <- tools::file_path_sans_ext(basename(input_file))
    # Extract date from shift_datetime if possible
    date_part <- gsub("[^0-9]", "", strsplit(shift_datetime, " ")[[1]][1])
    output_filename <- paste0("WPA-", date_part, "_", input_basename, "_", 
                             gsub("[^A-Za-z0-9]", "", condition), ".csv")
    output_path <- file.path(output_dir, output_filename)
    
    # Write output with UTF-8 encoding for cross-platform compatibility
    write.csv(final_output, output_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
    cat("Created:", output_path, "\n")
  }
  
  cat("\nConversion complete!\n")
  invisible(NULL)
}

