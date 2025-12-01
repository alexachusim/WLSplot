# Example script for plotting worm paralysis assays using WPA_autoplot
# 
# This script demonstrates how to:
# 1. Convert raw paralysis data to WPA format using WPA_convert()
# 2. Plot the converted data using WPA_autoplot()

# Load the WPA functions, WPA_convert.R and WPA_autoplot.R
source("/Users/alexachusim/Documents.local/GitHub/WLSplot/WPA_plot/R/WPA_convert.R")
source("/Users/alexachusim/Documents.local/GitHub/WLSplot/WPA_plot/R/WPA_autoplot.R")

# Install required packages if not already installed
# install.packages(c("ggplot2", "svglite", "RColorBrewer", "survival", "ggExtra", "ggtext", "ggfortify", "plyr", "markdown"))

# Load required libraries
library(ggplot2)
library(svglite)
library(RColorBrewer)
library(survival)
library(ggExtra)
library(ggtext)
library(ggfortify)
library(plyr)
library(markdown)
library(scales)

# STEP 1: Convert raw paralysis data to WPA format
# ------------------------------------------------
# Specify the path to your raw paralysis data file
input_file <- "/Users/alexachusim/Downloads/Mupi Paralysis Pilot 110725 Data Collection Attempt 2.csv"
output_dir <- "/Users/alexachusim/Downloads/WPA_test"

# Optional: specify worm strain and bacteria if known
worm_strain <- "IDK"  # Leave blank to fill in manually later
bacteria <- "IDK"     # Leave blank to fill in manually later

# Run the conversion
# This will create separate CSV files for each condition (DMSO, mupi-0.6, etc.)
WPA_convert(input_file = input_file, 
           output_dir = output_dir,
           worm_strain = worm_strain,
           bacteria = bacteria)

# STEP 2: Plot the converted data
# --------------------------------
# After conversion, place all the WPA-formatted CSV files in a directory
# and run WPA_autoplot() from that directory

# Set working directory to where your converted CSV files are located
setwd("/Users/alexachusim/Downloads/WPA_test")

# Verify files are present
cat("CSV files in current directory:\n")
print(list.files(pattern = "*.csv"))

# Run the plotting function
# CRITICAL: If CSV files are in the CURRENT directory (not subdirectories),
# you MUST specify assay_directories = c(".")
WPA_autoplot(
  assay_type = "Treatment",  # Options: "Treatment", "Drug", or "Genotype"
  assay_directories = c("."),  # IMPORTANT: Use "." for current directory!
  plot_individual_assays_to_control = TRUE,  # Set to FALSE if you only want the combined plot
  Vehicle = "DMSO",  # Control condition for statistics
  document_researchers = FALSE,  # Set to TRUE to include researcher names in caption
  Temperature = FALSE  # Set to TRUE if you want to include temperature in caption
)

# After running, check what was created:
cat("\nPlots created:\n")
print(list.files("plots"))
cat("\nStats created:\n")
print(list.files("stats"))

# The function will create:
# - A "plots" directory with SVG files
# - A "stats" directory with statistical comparison results
# - Main plot: Shows all conditions
# - Individual plots: Shows each significant condition compared to control

# Output files:
# - plots/[directory_name].svg - Combined plot with all conditions
# - plots/SIG-[directory_name]-1.svg - First significant condition vs control
# - plots/SIG-[directory_name]-2.svg - Second significant condition vs control
# - etc.

# Statistical files:
# - stats/[condition].csv - Log-rank test results for each condition vs control

