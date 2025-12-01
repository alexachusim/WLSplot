# WPA_plot Implementation Summary

## Overview
Created a complete paralysis assay analysis package (WPA_plot) that adapts WLSplot for paralysis experiments with the following key changes:

### Key Modifications

1. **Time Units**: Days → Hours
2. **X-axis Label**: "Days of adulthood" → "Hours since shift"
3. **Y-axis Label**: "Percent alive" → "Percent non-paralyzed"
4. **Default Control**: N2/L4440 → DMSO
5. **Metadata Field**: "Date FUDR Added" → "Date and Time of Shift"
6. **Event Type**: Death → Paralysis

## Files Created

### `/WPA_plot/R/WPA_convert.R`
**Purpose:** Converts raw paralysis data collection format to WLSplot-compatible format

**Input Format:**
- Wide format CSV with time points as columns
- Each time block has 9 columns: Condition, Plate-Number, Total-Worms, Non-Paralyzed, New-Paralyzed, Total-Paralyzed, Crawled-Off, Other, Offspring-Count
- Hours tracked in row 2 (e.g., "20 hours", "28 hours", etc.)
- Metadata in row 1 (DATE AND TIME OF SHIFT)

**Output Format:**
- Separate CSV file for each condition
- Filename pattern: `WPA-{date}_{originalfilename}_{condition}.csv`
- Format matches WLSplot structure with:
  - Rows for each plate and event type (Non-paralyzed, Paralyzed, Missing-Crawl-off)
  - Columns for each time point (hour values)
  - Metadata rows at top (Strain, Bacteria, Treatment, etc.)

**Key Features:**
- Automatically extracts time points from header row
- Groups data by condition (DMSO, mupi-0.6, mupi-0.8, etc.)
- Extracts shift datetime for metadata
- Uses only "New-Paralyzed" counts (not cumulative Total-Paralyzed)

### `/WPA_plot/R/WPA_autoplot.R`
**Purpose:** Creates publication-quality survival-style plots for paralysis data

**Modified from WLS_autoplot.R with:**
- Renamed variables: `lifespan_data` → `paralysis_data`, `MeanWLS` → `MeanHPA` (Hours to Paralysis)
- Updated function parameters: `lifespan_type` → `assay_type`, `lifespan_directories` → `assay_directories`
- Changed time column: `Day` → `Hour` throughout
- Updated plot labels:
  - Y-axis: "Percent non-paralyzed"
  - X-axis: "Hours since shift"
  - Legend: "Sample (mean hours to paralysis, N)"
- Default control: DMSO (in `Vehicle` parameter)

**Key Features:**
- Kaplan-Meier survival curves (where survival = non-paralyzed)
- Automatic statistical comparison to control (log-rank test)
- Creates combined plot + individual significant comparisons
- Outputs SVG plots and CSV statistics files

### `/WPA_plot/Examples/BLANK_WPA_file.csv`
**Purpose:** Template for manual data entry in WPA format

**Structure:**
- Metadata rows (Strain, Bacteria, Treatment, Date, Initials)
- Column B header: "Hour" (instead of "Day")
- Row types: Non-paralyzed, Paralyzed, Missing-Crawl-off, Missing-Dead, Missing
- 8 plates x 5 row types = 40 data rows
- Columns 3+ for time point data (hours)

### `/WPA_plot/Examples/Example_WPA_autoplot.R`
**Purpose:** Example script showing complete workflow

**Contents:**
- How to source the functions
- Required packages to install/load
- Step-by-step conversion process
- Step-by-step plotting process
- Parameter explanations
- Output file descriptions

### `/WPA_plot/README.md`
**Purpose:** Complete documentation for WPA_plot package

**Sections:**
- Quick start guide
- Installation instructions
- Function reference with all parameters
- Input/output format specifications
- Example workflow
- Comparison table: WLSplot vs WPA_plot
- Troubleshooting guide
- Citation information

### `/WPA_plot/test_conversion.R`
**Purpose:** Test script for converting the sample data file

## Conversion Logic

### How WPA_convert() Works

1. **Read raw CSV** with paralysis data
2. **Extract metadata** from row 1 (shift datetime)
3. **Parse time points** from row 2 (finds all "XX hours" entries)
4. **Identify time blocks** - each time point starts a 9-column block
5. **Extract unique conditions** from first block
6. **For each condition:**
   - Loop through all time points
   - For each time point, extract data from correct column offsets:
     - Condition: -1 from hour column
     - Plate-Number: 0 (at hour column)  
     - Non-Paralyzed: +2
     - New-Paralyzed: +3
     - Crawled-Off: +5
   - Build plate-wise data structure
   - Convert to WLSplot row format (1 row per plate per event type)
   - Add metadata rows at top
   - Write to CSV file

### Column Offsets in Raw Data

**IMPORTANT:** In row 2, "XX hours" appears at position N (the `block_start`).
In row 4 and data rows, that same column N contains "Condition".

Each time block has this structure (relative to `block_start`):
```
Col block_start+0: Condition (at the hour marker position)
Col block_start+1: Plate-Number
Col block_start+2: Total-Worms (ignored)
Col block_start+3: Non-Paralyzed
Col block_start+4: New-Paralyzed ← **THIS IS WHAT WE USE**
Col block_start+5: Total-Paralyzed (ignored)
Col block_start+6: Crawled-Off
Col block_start+7: Other
Col block_start+8: Offspring-Count (ignored)
```

**Bug Fix (v1.1):** Original implementation had all offsets wrong by 1, resulting in empty converted files. Corrected in commit fixing column offset calculations.

## How to Use

### Basic Workflow

```r
# 1. Convert raw data
source("WPA_plot/R/WPA_convert.R")
WPA_convert(
  input_file = "/path/to/Paralysis_Data.csv",
  output_dir = "/output/directory"
)

# 2. Organize converted files
# Create a subdirectory and put related CSV files together

# 3. Plot
source("WPA_plot/R/WPA_autoplot.R")
library(ggplot2)
library(svglite)
library(RColorBrewer)
library(survival)
library(scales)
# ... other libraries ...

setwd("/directory/with/csv/files")
WPA_autoplot(assay_type = "Treatment", Vehicle = "DMSO")
```

### Output Files

After running `WPA_autoplot()`:
- `plots/[directory_name].svg` - Combined plot with all conditions
- `plots/SIG-[directory_name]-1.svg` - First significant vs control
- `plots/SIG-[directory_name]-2.svg` - Second significant vs control
- `stats/[condition].csv` - Log-rank test results for each condition

## Testing

To test with the provided sample data:

```r
source("WPA_plot/R/WPA_convert.R")
WPA_convert(
  input_file = "/Users/alexachusim/Downloads/Mupi Paralysis Pilot 110725 Data Collection Attempt 2.csv",
  output_dir = "/Users/alexachusim/Documents.local/GitHub/WLSplot/WPA_plot/Examples",
  worm_strain = "",
  bacteria = ""
)
```

Expected output: 5 CSV files (one for each condition: DMSO, mupi-0.6, mupi-0.8, mupi-1.0, mupi-1.2)

## Notes

### Critical Usage Note: assay_directories Parameter

**By default,** `WPA_autoplot()` looks for **subdirectories** containing CSV files, not files in the current directory. This is inherited from the original WLS_autoplot behavior.

**If your CSV files are in the current directory**, you MUST specify:
```r
WPA_autoplot(assay_type = "Treatment", assay_directories = c("."), ...)
```

**Directory structure examples:**

Option A - Files in current directory (requires `assay_directories = c(".")`):
```
WPA_test/
  ├── WPA-date_file_DMSO.csv
  ├── WPA-date_file_mupi06.csv
  └── ...
```

Option B - Files in subdirectories (default behavior works):
```
Analysis/
  └── Experiment1/
      ├── WPA-date_file_DMSO.csv
      ├── WPA-date_file_mupi06.csv
      └── ...
```

### Event Type Mapping
- **Non-paralyzed** → equivalent to "Alive" in lifespan
- **Paralyzed** → equivalent to "Dead" in lifespan (uses New-Paralyzed counts)
- **Missing-Crawl-off** → censored events
- **Missing-Dead** → censored events
- **Missing** → censored events

### Statistical Analysis
- Uses same log-rank (Mantel-Cox) test as WLSplot
- Compares each treatment to control (DMSO)
- Significance levels: * p<0.05, ** p<0.01, *** p<0.001
- Results saved as CSV in stats/ directory

### Plot Customization
Users can customize:
- Colors: `col_list` parameter
- Control name: `Vehicle` parameter
- Include researchers: `document_researchers` parameter
- Include temperature: `Temperature` parameter
- Individual plots: `plot_individual_assays_to_control` parameter

## Future Enhancements

Potential improvements:
1. Add support for `processed_dir_path` in WPA_autoplot (currently returns error message)
2. Add confidence intervals option
3. Add support for multiple controls
4. Create R package structure with proper NAMESPACE and documentation
5. Add unit tests
6. Add support for .ods and .xlsx input files in conversion

## Integration with WLSplot

WPA_plot is designed as a standalone module but follows WLSplot conventions:
- Similar file structure (R/, Examples/, man/)
- Compatible output format
- Similar plotting aesthetic
- Same statistical approach
- Uses same R packages

Users familiar with WLSplot will find WPA_plot intuitive to use.

