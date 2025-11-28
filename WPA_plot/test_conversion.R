# Test script to convert the sample paralysis data
source("R/WPA_convert.R")

# Convert the sample file
WPA_convert(input_file = "/Users/alexachusim/Downloads/Mupi Paralysis Pilot 110725 Data Collection Attempt 2.csv",
            output_dir = "/Users/alexachusim/Documents.local/GitHub/WLSplot/WPA_plot/Examples",
            worm_strain = "",
            bacteria = "")

