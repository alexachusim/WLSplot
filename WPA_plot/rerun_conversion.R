# Re-run conversion with fixed script

# Load the FIXED conversion function
source("/Users/alexachusim/Documents.local/GitHub/WLSplot/WPA_plot/R/WPA_convert.R")

# Delete old empty files
old_files <- list.files("/Users/alexachusim/Downloads/WPA_test", 
                        pattern = "^WPA-.*\\.csv$", 
                        full.names = TRUE)
file.remove(old_files)

# Run conversion again with correct column offsets
WPA_convert(
  input_file = "/Users/alexachusim/Downloads/Mupi Paralysis Pilot 110725 Data Collection Attempt 2.csv",
  output_dir = "/Users/alexachusim/Downloads/WPA_test",
  worm_strain = "IDK",
  bacteria = "IDK"
)

cat("\n=== Conversion complete! ===\n")
cat("Checking file sizes...\n")

# Verify files have data
new_files <- list.files("/Users/alexachusim/Downloads/WPA_test", 
                        pattern = "^WPA-.*\\.csv$", 
                        full.names = TRUE)
for (f in new_files) {
  size <- file.info(f)$size
  lines <- length(readLines(f))
  cat(basename(f), "- Size:", size, "bytes, Lines:", lines, "\n")
}

