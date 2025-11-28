# Example script for plotting worm paralysis assays using WPA_autoplot
# 
# This script demonstrates how to:
# 1. Convert raw paralysis data to WPA format using WPA_convert()
# 2. Plot the converted data using WPA_autoplot()

# Load the WPA functions
source("../R/WPA_convert.R")
source("../R/WPA_autoplot.R")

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
input_file <- "path/to/your/Paralysis_Data.csv"
output_dir <- "path/to/output/directory"

# Optional: specify worm strain and bacteria if known
worm_strain <- ""  # Leave blank to fill in manually later
bacteria <- ""     # Leave blank to fill in manually later

# Run the conversion
# This will create separate CSV files for each condition (DMSO, mupi-0.6, etc.)
# WPA_convert(input_file = input_file, 
#             output_dir = output_dir,
#             worm_strain = worm_strain,
#             bacteria = bacteria)

# STEP 2: Plot the converted data
# --------------------------------
# After conversion, place all the WPA-formatted CSV files in a directory
# and run WPA_autoplot() from that directory

# Set working directory to where your converted CSV files are located
# setwd("path/to/converted/csv/files")

# Run the plotting function
WPA_autoplot(assay_type = "Treatment",  # Options: "Treatment", "Drug", or "Genotype"
             plot_individual_assays_to_control = TRUE,  # Set to FALSE if you only want the combined plot
             Vehicle = c("DMSO", "Vehicle"),  # Control condition for statistics
             document_researchers = TRUE,  # Include researcher names in caption
             Temperature = FALSE)  # Set to TRUE if you want to include temperature in caption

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

