#' Plot WPA (Worm Paralysis Assay) or return data by worm
#'
#' @param assay_type This is where you put in what the assay type is. Accepted inputs: "Treatment", "Drug", "Genotype"
#' @param plot_individual_assays_to_control If TRUE, the individual assay plots compared to the control will be made.
#' @param assay_directories Directory in which will have all directories that are needed to be processed.
#' @param return_data If TRUE, this will return the data used for instead of making a graph survival plotting. This function cannot be done in batch processing files and will stop at the first directory
#' @param writeout_data #If TRUE, the data will be written out as a csv.
#' @param Vehicle If drug/treatment experiment, what was the control, which would be used for stats.
#' @param Wild_type If Genotype experiment, what was the control, which would be used for stats description
#' @param col_list This controls the color of the assay plot lines.
#' @param document_researchers If TRUE, it will put the researchers names at the bottom of the plot.
#' @param omit_file Pattern of file to omit in the analysis.
#' @param processed_dir_path Pass in a processed file if you'd like to skip the processing from the raw data collection spreadsheet provided
#' @param researchers default is to start with an empty vector as researchers.
#' @param Temperature If TRUE, the temperature will be provided in the plot.
#' @param censored_plate What the censored plate code is. 'x' by default. 
#' @return Function can return the data that is used for paralysis plotting, or it saves paralysis plots out to the working directory.
#' @export WPA_autoplot
#'
#' @import ggplot2
#' @import svglite
#' @import RColorBrewer
#' @import survival
#' @import ggExtra
#' @import survival
#' @import ggtext
#' @import ggfortify
#' @import plyr
#' @import markdown
#'
#
# This function was adapted from WLS_autoplot by Blaise Mariner for worm paralysis assays
#'
#' 
WPA_autoplot <- function (assay_type = "Treatment", #this is where you put in what the assay type is. Accepted inputs: "Treatment", "Drug", "Genotype"
                          plot_individual_assays_to_control = TRUE, #if you do not want the individual assays plotted, pass in FALSE
                          assay_directories = list.dirs()[list.dirs()!="." & grepl("plots", list.dirs()) == FALSE & grepl("stats", list.dirs()) == FALSE], #This gets all the directories in which you want to plot the spreadsheets
                          return_data = FALSE, #If TRUE, return the data used for plotting. This function cannot be done in batch processing files and will stop at the first directory
                          writeout_data = FALSE, #If TRUE, the data will be written out as a csv.
                          Vehicle = c("DMSO", "Vehicle"), #If drug/treatment experiment, what was the control, which would be used for stats
                          Wild_type = c("Wild type", "Wild-type", "Wildtype", "wild type", "wildtype", "wild-type", "N2"), #If Genotype experiment, what was the control, which would be used for stats
                          col_list = append(c("black", "red"),brewer.pal(8,"Set1")[3:8]), #This controls the color of the assay plot lines
                          document_researchers = TRUE, #If TRUE, it will put the researchers names at the bottom of the plot.
                          omit_file = "stack", #Pattern of file to omit in the analysis.
                          processed_dir_path = FALSE, #pass in a processed file if you'd like to skip the processing from the raw data collection spreadsheet provided
                          researchers = as.character(c()), #default is to start with an empty vector as researchers.
                          Temperature = FALSE, #do you want to include the temperature in the plot?
                          censored_plate = 'x' #what is written on the plate if there is a censored plate 
){

  if (processed_dir_path == FALSE){
    starting_dir <- getwd()

    for (directory in assay_directories){
      
      print(paste0("Analyzing ", directory))
      
      #make sure we are starting fresh.
      paralysis_data <- data.frame("Hour" = c(), "status" = c(), "Genotype" = c(),
                                  "Treatment"=c(), "Bacteria"=c(), "MeanHPA" = c(), "N_worms" = c())
      
      directory <- sub("\\.", "", directory)

      # change the working directory to the directory within the assay_directories directory
      setwd(file.path(starting_dir, directory))
      
      #for each assay file, build the results table that is going to be plotted.
      assay_files <- list.files(pattern="\\.csv")[grepl(paste0(omit_file), list.files(pattern="\\.csv"))==FALSE]
      plot_title <- sub("/", "", directory) #Title of the plot. Default is to grab the last directory in the working directory.
      data_summary <- data.frame("Hour" = c(), "Paralyzed" = c(), "Censored" = c(), 
                                 "Bacteria" = c(), "Strain" = c(), "Treatment" = c(),
                                 "Temperature" = c())
      for (file in assay_files) {
        new_assay_csv <- as.data.frame(read.csv(file, header = F, fileEncoding = "UTF-8"))
        # get the experimental info (worm strain, bacteria, treatment, researchers running the experiment)
        # Initialize strain variable to avoid "object not found" error
        strain <- "No strain input"
        
        for (row_ in 1:nrow(new_assay_csv)){
          if (sum(grepl("Strain", new_assay_csv[row_,1:10], ignore.case = TRUE))){
            strain_col <- grep("Strain", new_assay_csv[row_,1:10], ignore.case = TRUE)
            strain <- new_assay_csv[row_, (strain_col + 1)] #[row,col] in R
            
            i=1
            while (is.na(strain) || strain == "") {
              strain <- new_assay_csv[row_, (strain_col + 1 + i)]
              i <- i + 1
              if (i > 50) {
                strain <- "No strain input"
                break
              }
            }
            
            #if the strain name has a gene name in it, italicize it.
            if (grepl("[a-z]{3}-[0-9]{1}", strain) |
                grepl("[a-z]{4}-[0-9]{1}", strain) |
                grepl("[a-z]{3}-[0-9]{2}", strain) |
                grepl("[a-z]{4}-[0-9]{2}", strain)) {
              strain <- paste0("<i>", strain, "</i>") # Markdown formatting for italics
            }
            break
          }
        }
        # Initialize bacteria variable to avoid "object not found" error
        bacteria <- "No bacteria input"
        
        for (row_ in 1:nrow(new_assay_csv)){
          if (sum(grepl("Bacteria", new_assay_csv[row_,], ignore.case = TRUE))){
            bacteria_col <- grep("Bacteria", new_assay_csv[row_,], ignore.case = TRUE)
            bacteria <- new_assay_csv[row_, (bacteria_col + 1)] #[row,col] in R
            i=1
            while (is.na(bacteria) || bacteria == "") {
              bacteria <- new_assay_csv[row_, (bacteria_col + 1 + i)]
              i <- i + 1
              if (i > 50) {
                bacteria <- "No bacteria input"
                break
              }
            }
            break
          }
        }
        # Initialize treatment variable to avoid "object not found" error
        treatment <- "No treatment input"
        
        for (row_ in 1:nrow(new_assay_csv)){
          if (sum(grepl("Treatment", new_assay_csv[row_,], ignore.case = TRUE))){
            treatment_col <- grep("Treatment", new_assay_csv[row_,], ignore.case = TRUE)
            treatment <- new_assay_csv[row_, (treatment_col + 1)] #[row,col] in R
            i=1
            while (is.na(treatment) || treatment == "") {
              treatment <- new_assay_csv[row_, (treatment_col + 1 + i)]
              i <- i + 1
              if (i > 50) {
                treatment <- "No treatment input"
                break
              }
            }
            break
          }
        }
        
        if (Temperature){
          for (row_ in 1:nrow(new_assay_csv)){
            if (sum(grepl("Temp", new_assay_csv[row_,]))){
              temperature <- new_assay_csv[row_, (grep("Temp", new_assay_csv[row_,])+1)] #[row,col] in R
              i=1
              if (is.na(temperature)) {
                temperature <- "No temp input"
              }
            }
          }
        } else {
          temperature = NA
        }
        
        if (document_researchers){
          for (row_ in 1:nrow(new_assay_csv)){
            if (sum(grepl("Initials", new_assay_csv[row_,]))){
              researchers = unique(append(researchers, unique(as.character(new_assay_csv[row_,
                                                                                            ((grep("Initials", new_assay_csv[row_,]))+1):ncol(new_assay_csv)]))))
              researchers <- researchers[researchers != "NA"]
              researchers <- researchers[!is.na(researchers)]
              researchers <- researchers[researchers != ""]
              break
            }
          }
        } else {
          researchers = NULL
        }
        
        for (row_ in 1:nrow(new_assay_csv)){
          if (sum(grepl("Plate", new_assay_csv[row_,]))){
            colnames(new_assay_csv) <- new_assay_csv[row_,]
            new_assay_csv <- new_assay_csv[row_+1:nrow(new_assay_csv),2:ncol(new_assay_csv)]
            break
          }
        }
        
        for (row_ in 5:nrow(new_assay_csv)){
          if (is.na(new_assay_csv[row_, 1])){
            new_assay_csv <- new_assay_csv[1:row_-1,]
            break
          }
        }

        for (row_ in rownames(new_assay_csv)){
          if (censored_plate %in% new_assay_csv[row_,]){
            new_assay_csv <- new_assay_csv[rownames(new_assay_csv) != row_,]
          }
        }  
        
        #now convert the inputted counts to something we can graph
        for (hour in 2:ncol(new_assay_csv)){
          if (is.na(new_assay_csv[1,hour]) == FALSE){
            hour_ <- as.numeric(colnames(new_assay_csv)[hour])
            
            paralyzed <- as.numeric(na.omit(new_assay_csv[grepl("Paralyzed", new_assay_csv$Hour) & !grepl("Non", new_assay_csv$Hour), hour]))
            if (length(paralyzed) > 0) {
              paralyzed <- sum(paralyzed)
            } else {
              paralyzed <- 0
            }
            
            censored <- as.numeric(na.omit(new_assay_csv[grepl("Missing", new_assay_csv$Hour), hour]))
            if (length(censored) > 0) {
              censored <- sum(censored)
            } else {
              censored <- 0
            }
            
            data_summary_ <- data.frame("Hour" = hour_, "Paralyzed" = paralyzed, "Censored" = censored, 
                                        "Bacteria" = bacteria, "Strain" = strain, "Treatment" = treatment,
                                        "Temperature" = temperature)
            data_summary <- rbind(data_summary, data_summary_)
          }
        }
      }
      
      data_summary$label_ <- paste0(data_summary$Bacteria, data_summary$Strain, data_summary$Treatment)
      
      ####
      worm_res <- data.frame("Hour" = c(), "status" = c(), "Strain" = c(),
                             "Treatment" = c(), "Bacteria" = c())
      
      for (condition in unique(data_summary$label_)){
        data_summary_ <- data_summary[data_summary$label_ == condition,]
        # Use unique hours to avoid duplicate processing
        for (hour_ in unique(data_summary_$Hour)){
          recorded = FALSE
          # Extract values and take first element to ensure scalar (handles any duplicates)
          censored <- data_summary_$Censored[data_summary_$Hour == hour_][1]
          strain <- data_summary_$Strain[data_summary_$Hour == hour_][1]
          treatment<- data_summary_$Treatment[data_summary_$Hour == hour_][1]
          bacteria<- data_summary_$Bacteria[data_summary_$Hour == hour_][1]
          
          # Ensure censored is a scalar value, default to 0 if NA
          if (is.na(censored)) {
            censored <- 0
          }
          
          if (censored > 0){
            worm_res_ <- data.frame("Hour" = rep(hour_, censored),
                                    "status" = rep(0, censored),
                                    "Strain" = rep(strain, censored),
                                    "Treatment" = rep(treatment, censored),
                                    "Bacteria" = rep(bacteria, censored))
            recorded = TRUE
          }
          
          # Extract paralyzed and take first element to ensure scalar
          paralyzed <- data_summary_$Paralyzed[data_summary_$Hour == hour_][1]
          
          # Ensure paralyzed is a scalar value, default to 0 if NA
          if (is.na(paralyzed)) {
            paralyzed <- 0
          }
          
          if (paralyzed > 0){
            if (recorded == TRUE) {
              worm_res_paralyzed <- data.frame("Hour" = rep(hour_, paralyzed),
                                      "status" = rep(1, paralyzed),
                                      "Strain" = rep(strain, paralyzed),
                                      "Treatment" = rep(treatment, paralyzed),
                                      "Bacteria" = rep(bacteria, paralyzed))
              worm_res_ <- rbind(worm_res_, worm_res_paralyzed)
            } else {
              worm_res_ <- data.frame("Hour" = rep(hour_, paralyzed),
                                      "status" = rep(1, paralyzed),
                                      "Strain" = rep(strain, paralyzed),
                                      "Treatment" = rep(treatment, paralyzed),
                                      "Bacteria" = rep(bacteria, paralyzed))
            }
            recorded = TRUE
          }
          
          if (recorded) {
            worm_res <- rbind(worm_res, worm_res_)
          }
        }
      }
      
      # calculating some of the stuff
      worm_res$Hour <- as.numeric(worm_res$Hour)
      worm_res$status <- as.numeric(worm_res$status)
      
      #calculating N and mean HPA (Hours to Paralysis)
      worm_res$label_ <- paste0(worm_res$Strain, worm_res$Treatment, worm_res$Bacteria)
      for (condition in unique(worm_res$label_)) {
        N_worms <- nrow(worm_res[worm_res$status == 1 & worm_res$label_ == condition,])
        MeanHPA <- mean(worm_res$Hour[worm_res$status == 1 & worm_res$label_ == condition])
        worm_res$N_worms[worm_res$label_ == condition] <- N_worms
        worm_res$MeanHPA[worm_res$label_ == condition] <- MeanHPA
      }
      paralysis_data <- worm_res

      # let's get the labeling for the type of experiment going
      control_found = FALSE
      if (assay_type == "Genotype"| assay_type == "Strain") {
        paralysis_data$assay_type <- "" #empty bcs all this is used for is to create the label below

        for (i in Wild_type){
          if (i %in% paralysis_data$Strain) {
            control <- i
            control_found = TRUE
          }
        }

      } else if (assay_type == "Drug" | assay_type == "Treatment"){
        paralysis_data$assay_type <- paralysis_data$Treatment

        for (i in Vehicle){
          if (i %in% paralysis_data$Treatment) {
            control <- i
            control_found = TRUE
          }
        }

      } else {
        setwd(starting_dir)
        return("Error. Did you put in the correct assay_type keyword argument?")
      }

      if (control_found == FALSE){
        setwd(starting_dir)
        return("Error. Did you put in the correct Vehicle keyword argument?")
      }

      if (assay_type == "Genotype") {
        #create the label that is going to be used for the plots, without the astricks, which will be added in a second.
        paralysis_data$label_ <- paste0(paralysis_data$Strain, " (", round(paralysis_data$MeanHPA,1), ", ", paralysis_data$N_worms, ")")
      } else {
        #create the label that is going to be used for the plots, without the astricks, which will be added in a second.
        paralysis_data$label_ <- paste0(paralysis_data$Strain, " + ", paralysis_data$assay_type, " (", round(paralysis_data$MeanHPA,1), ", ", paralysis_data$N_worms, ")")
      }


      # save the data out as a csv option
      if (return_data){
        setwd(starting_dir)
        return(paralysis_data[,c("Hour", "status", "Strain", "Treatment", "Bacteria", "label_", "N_worms", "MeanHPA")])
      }
      if (writeout_data){
        write.csv(paralysis_data[,c("Hour", "status", "Strain", "Treatment", "Bacteria", "label_", "N_worms", "MeanHPA")], "paralysis_data.csv")
      }

    #STATS TIME

    # Conducting the statistics in comparison to the control for each sample
    paralysis_data$asterisk <- ""
    for (experimental_condition in (unique(paralysis_data$label_[grepl(paste0(control), paralysis_data$label_)==F]))){
      for_stats <- paralysis_data[paralysis_data$label_ == paste(unique(paralysis_data$label_[grepl(paste0(control), paralysis_data$label_)])) |
                         paralysis_data$label_ ==  experimental_condition,]

      # use the log rank stats test that is able to use censored data
      # https://www.emilyzabor.com/tutorials/survival_analysis_in_r_tutorial.html#Comparing_survival_times_between_groups
      stats_result <- survdiff(Surv(Hour, status) ~ label_, data = for_stats)
      
      stats_result_out <- data.frame("label" = experimental_condition, "p-value" = stats_result$pvalue, "")
      
      if (dir.exists("stats") == FALSE) {
        dir.create("stats")
      }
      
      write.csv(x = capture.output(stats_result), paste0("stats/",gsub("<","", gsub("/", "", gsub("i>", "",experimental_condition))), ".csv"))
      
      stats_pval <- stats_result$pvalue
      if (stats_pval < 0.001){
        paralysis_data$asterisk[paralysis_data$label_ ==  experimental_condition] <- "***"
      } else if (stats_pval < 0.01){
        paralysis_data$asterisk[paralysis_data$label_ ==  experimental_condition] <- "**"
      } else if (stats_pval < 0.05) {
        paralysis_data$asterisk[paralysis_data$label_ ==  experimental_condition] <- "*"
      }
    }

    # Changing the label to represent the corresponding asterisk
    paralysis_data$label <- paste0(paralysis_data$label_, paralysis_data$asterisk)

    if (assay_type == "Treatment" | assay_type == "Drug"){
      #order the conditions to always lead with the control (and it will be black in the plot_out)
      # for treatment conditions, we want to sort by the concentration value and lead with the control
      paralysis_data$label <- factor(paralysis_data$label, levels = c(paste(unique(paralysis_data$label[grepl(paste0(control), paralysis_data$label)])),
                                                paste(unique(paralysis_data$label[grepl(paste0(control), paralysis_data$label)==F]))))

      paralysis_data <- paralysis_data[order(paralysis_data$label),]
    } else {
      #order the conditions to always lead with the control (and it will be black in the plot_out)
      # in genotype assays, we will just sort by if the sample was found to have a significant difference
      paralysis_data$label <- factor(paralysis_data$label, levels = c(paste(unique(paralysis_data$label[grepl(paste0(control), paralysis_data$label)])),
                                                paste(unique(paralysis_data$label[grepl(")\\*\\*\\*$", paralysis_data$label)])),
                                                paste(unique(paralysis_data$label[grepl(")\\*\\*$", paralysis_data$label)])),
                                                paste(unique(paralysis_data$label[grepl(")\\*$", paralysis_data$label)])),
                                                paste(unique(paralysis_data$label[grepl(paste0(control), paralysis_data$label)==F & grepl("\\*", paralysis_data$label)==F]))))

      paralysis_data <- paralysis_data[order(paralysis_data$label),]
    }

    #fitting the kap meir survival curve (adapted for paralysis: 1-paralysis = survival)
    km_fit <- survfit(Surv(Hour, status) ~ label, data=paralysis_data)

    if (Temperature){
      if (document_researchers){
        caption_ <- paste0("*p<0.05, **p<0.01, ***p<0.001.\n",
                           "Temperature: ", temperature, "\n",
                           "Researchers: ", paste(researchers,collapse=', '),".")
      } else {
        caption_ <- paste0("*p<0.05, **p<0.01, ***p<0.001.\n",
                           "Temperature: ", temperature,".")
      }
    } else if (document_researchers) {
      caption_ <- paste0("*p<0.05, **p<0.01, ***p<0.001.\n",
                         "Researchers: ", paste(researchers,collapse=', '),".")
    } else {
      caption_ <- "*p<0.05, **p<0.01, ***p<0.001."
    }
    
    if (dir.exists("plots") == FALSE) {
      dir.create("plots")
    }


    plot_out <- autoplot(km_fit,conf.int=FALSE,surv.geom='line',surv.size=1,censor=FALSE) +
      ggtitle(paste(plot_title)) +
      labs(caption = paste(caption_))+
      ylab("Percent non-paralyzed")+
      xlab("Hours since shift")+
      scale_color_manual("Sample (mean hours to paralysis, N)",
                         values = col_list) +
      scale_y_continuous(expand = c(0,0), limits = c(0,1.05), labels=scales::percent)+
      scale_x_continuous(expand = c(0,0), limits = c(0,(max(round(max(paralysis_data$Hour)+1, -1), 25)))) +
      theme(axis.text.x = element_text(angle=0),
            plot.title = element_markdown(family = "sans", size =30, hjust = 0.5, color="black"), # Title size and font.
            plot.caption = element_text(family = "sans", size = 18, color="black"), # Subtitle size and font.
            axis.text = element_text(family = "sans", size = 18, color="#303030", face='bold'), # Size and font of x and y values.
            axis.title = element_text(family = "sans", size = 25, color="black", face="bold"), # Size and font of x and y axes.
            panel.border = element_blank(),
            axis.line = element_line(colour = "black", linewidth = 1), #element_rect(colour = "black", fill = NA, size = 1), # Black border around the plot area.
            axis.ticks = element_line(colour = "black", linewidth = 1), # Style of x and y ticks.
            legend.key.size = unit(1, 'cm'),
            legend.key = element_rect(fill=NA),
            legend.text = element_markdown(family = "sans", size = 20),
            legend.title = element_text(family = "sans", face = "bold", size = 20),
            legend.background = element_blank(),
            legend.box.background = element_blank(),
            legend.text.align =	0,
            panel.background = element_blank(),
            panel.grid.major = element_line(colour = "lightgrey"),
            panel.grid.minor = element_line(colour = "lightgrey")#,
            # legend.position = c(0.85, 0.85)
      )

    #saving out the plots and writing it out
    svglite(paste0("plots/", plot_title, ".svg"), fix_text_size = F, width = 14)
    Sys.sleep(0.1)
    print(plot_out)
    Sys.sleep(0.1)
    dev.off()
    Sys.sleep(0.1)

    if (plot_individual_assays_to_control){
      #now we must plot the significant ones one by one
      result_significant <- paralysis_data[paralysis_data$asterisk %in% c("*","**","***") |
                                  grepl(paste0(control), paralysis_data$label),]
      i = 0
      for (label_significant_assay in unique(result_significant$label[grepl(paste0(control), result_significant$label)==F]))  {
        i <- i + 1

        #fitting the kap meir survival curve
        km_fit <- survfit(Surv(Hour, status) ~ label, data=result_significant[result_significant$label == label_significant_assay |
                                                                               grepl(paste0(control), result_significant$label),])
        
        plot_out <- autoplot(km_fit,conf.int=FALSE,surv.geom='line',surv.size=1,censor=FALSE) +
          ggtitle("") +
          labs(caption = paste0(caption_))+
          ylab("Percent non-paralyzed")+
          xlab("Hours since shift")+
          scale_color_manual("Sample (mean hours to paralysis, N)",
                             values = c(col_list[1], col_list[i+1])) +
          scale_y_continuous(expand = c(0,0), limits = c(0,1.05), labels=scales::percent)+
          scale_x_continuous(expand = c(0,0), limits = c(0,(max(round(max(paralysis_data$Hour)+1, -1), 25)))) +
          theme(axis.text.x = element_text(angle=0),
                plot.title = element_markdown(family = "sans", size =30, hjust = 0.5, color="black"), # Title size and font.
                plot.caption = element_text(family = "sans", size = 18, color="black"), # Subtitle size and font.
                axis.text = element_text(family = "sans", size = 18, color="#303030", face='bold'), # Size and font of x and y values.
                axis.title = element_text(family = "sans", size = 25, color="black", face="bold"), # Size and font of x and y axes.
                panel.border = element_blank(),
                axis.line = element_line(colour = "black", linewidth = 1), #element_rect(colour = "black", fill = NA, size = 1), # Black border around the plot area.
                axis.ticks = element_line(colour = "black", linewidth = 1), # Style of x and y ticks.
                legend.key.size = unit(1, 'cm'),
                legend.key = element_rect(fill=NA),
                legend.text = element_markdown(family = "sans", size = 20),
                legend.title = element_text(family = "sans", face = "bold", size = 20),
                legend.background = element_blank(),
                legend.box.background = element_blank(),
                legend.text.align =	0,
                panel.background = element_blank(),
                panel.grid.major = element_line(colour = "lightgrey"),
                panel.grid.minor = element_line(colour = "lightgrey")#,
                # legend.position = c(0.85, 0.85)
          )

        plot_title <- paste0("SIG-", sub("/", "", directory), "-", i)

        #saving out the plots and writing it out
        svglite(paste0("plots/", plot_title,".svg"), fix_text_size = F, width = 14)
        Sys.sleep(0.1)
        print(plot_out)
        Sys.sleep(0.1)
        dev.off()
        Sys.sleep(0.1)
        
      }
    }
    print("Completed with no errors")
  }
  } else {
    return("processed_dir_path functionality not yet implemented for WPA_autoplot")
  }
}

