# WPA_plot - Worm Paralysis Assay Plotting

WPA_plot is an extension of WLSplot designed specifically for analyzing and visualizing worm paralysis assay data. It converts raw paralysis data into survival-style curves showing the percentage of non-paralyzed worms over time.

## Overview

This package provides two main functions:
1. **WPA_convert()** - Converts raw paralysis data to WLSplot-compatible format
2. **WPA_autoplot()** - Creates publication-quality plots with statistical comparisons

## Installation

Make sure you have the required R packages installed:

```r
install.packages(c("ggplot2", "svglite", "RColorBrewer", "survival", 
                   "ggExtra", "ggtext", "ggfortify", "plyr", "markdown", "scales"))
```

## Quick Start

### Step 1: Convert Your Data

If you have raw paralysis data in the original collection format:

```r
source("WPA_plot/R/WPA_convert.R")

WPA_convert(
  input_file = "path/to/Paralysis_Data.csv",
  output_dir = "path/to/output",
  worm_strain = "",  # Optional: fill in manually if left blank
  bacteria = ""      # Optional: fill in manually if left blank
)
```

**Input format:** Raw paralysis data with columns like:
- Condition, Plate-Number, Non-Paralyzed, New-Paralyzed, Crawled-Off, etc.
- Hours as column headers
- Multiple time points across columns

**Output:** Separate WPA-formatted CSV files for each condition:
- `WPA-{date}_{originalname}_{condition}.csv`

### Step 2: Plot Your Data

```r
source("WPA_plot/R/WPA_autoplot.R")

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

# Set working directory to where your converted CSV files are
setwd("path/to/converted/files")

# Create plots
WPA_autoplot(
  assay_type = "Treatment",  # or "Drug", "Genotype"
  plot_individual_assays_to_control = TRUE,
  Vehicle = c("DMSO", "Vehicle"),  # Control condition
  document_researchers = TRUE,
  Temperature = FALSE
)
```

## Output

### Plots (SVG format)
- `plots/{directory_name}.svg` - Combined plot with all conditions
- `plots/SIG-{directory_name}-1.svg` - Individual significant comparisons

### Statistics
- `stats/{condition}.csv` - Log-rank test results vs control

## Data Format

### Input Data Structure (Raw Paralysis Data)
- Row 1: DATE AND TIME OF SHIFT
- Row 2: Hours Since Shift (20 hours, 28 hours, etc.)
- Row 3: Date and time of scoring, Person Scoring
- Row 4: Column headers (Condition, Plate-Number, Non-Paralyzed, New-Paralyzed, etc.)
- Row 5+: Data rows for each plate and condition

### WPA Format (After Conversion)
Similar to WLSplot format but with:
- **Hour** instead of Day in column B
- **Time points in hours** as column headers
- **Treatment** field contains the condition (e.g., DMSO, mupi-0.6)
- **Date FUDR Added** contains the shift datetime

## Plot Features

- **X-axis:** "Hours since shift"
- **Y-axis:** "Percent non-paralyzed"
- **Control:** DMSO (default)
- **Statistics:** Log-rank test comparing each condition to control
- **Significance:** * p<0.05, ** p<0.01, *** p<0.001
- **Legend:** Shows mean hours to paralysis and N for each condition

## Functions

### WPA_convert()
Converts raw paralysis assay data to WPA format.

**Parameters:**
- `input_file` - Path to raw paralysis CSV file
- `output_dir` - Directory for output files (default: same as input)
- `worm_strain` - Optional strain name (can fill manually later)
- `bacteria` - Optional bacteria name (can fill manually later)

### WPA_autoplot()
Creates paralysis survival curves with statistics.

**Parameters:**
- `assay_type` - "Treatment", "Drug", or "Genotype"
- `plot_individual_assays_to_control` - Create individual comparison plots
- `assay_directories` - Directories to process (default: all subdirectories)
- `Vehicle` - Control condition names (default: c("DMSO", "Vehicle"))
- `Wild_type` - For genotype experiments
- `col_list` - Custom colors for plot lines
- `document_researchers` - Include researcher names in caption
- `Temperature` - Include temperature in caption
- `return_data` - Return data instead of plotting
- `writeout_data` - Write data to CSV

## Example Workflow

```r
# 1. Convert raw data
source("WPA_plot/R/WPA_convert.R")
WPA_convert(
  input_file = "~/Downloads/Mupi_Paralysis_Data.csv",
  output_dir = "~/paralysis_analysis"
)

# 2. Create directory structure
# Move converted CSV files into a subdirectory, e.g., "Mupi_Experiment/"

# 3. Plot
source("WPA_plot/R/WPA_autoplot.R")
library(ggplot2)
library(svglite)
library(RColorBrewer)
library(survival)
library(scales)

setwd("~/paralysis_analysis")

WPA_autoplot(
  assay_type = "Treatment",
  Vehicle = "DMSO"
)

# 4. Find your plots in plots/ directory and stats in stats/ directory
```

## Blank Template

A blank WPA template is provided in `Examples/BLANK_WPA_file.csv` for manual data entry in the WPA format.

## Citation

If using WPA_plot, please cite the original WLSplot paper:

Mariner, BL; Peterson, J; Taylor, JC; Achusim, AT; McCormick, MA (2023). Easy *C. elegans* Worm Lifespan Plotting and Statistics with WLSplot. *microPublication Biology*. 10.17912/micropub.biology.000991.

## Differences from WLSplot

| Feature | WLSplot | WPA_plot |
|---------|---------|----------|
| Time unit | Days | Hours |
| X-axis | Days of adulthood | Hours since shift |
| Y-axis | Percent alive | Percent non-paralyzed |
| Event tracked | Death | Paralysis |
| Default control | N2, L4440 | DMSO |
| Metadata field | Date FUDR Added | Date and Time of Shift |

## Troubleshooting

### Common Issues

1. **"Error: Cannot find control"**
   - Make sure your control condition name matches the `Vehicle` parameter
   - Check for typos or extra spaces in condition names

2. **"No CSV files found"**
   - Ensure you're in the correct working directory
   - Check that CSV files are not in "plots" or "stats" subdirectories

3. **Missing data points**
   - Verify the conversion step completed successfully
   - Check that time points have valid hour values (>= 0)

4. **Plot doesn't show significance**
   - Log-rank p-value may be > 0.05
   - Check stats/ directory for actual p-values

## Contact

For questions or issues, please refer to the main WLSplot repository:
https://github.com/labmccormick/WLSplot

