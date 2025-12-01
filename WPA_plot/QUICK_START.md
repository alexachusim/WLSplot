# WPA_plot Quick Start Guide

## Most Common Issues & Solutions

### Issue 1: No Plots Created (`character(0)`)

**Symptom:** Running `WPA_autoplot()` completes but `list.files("plots")` returns `character(0)`

**Cause:** Missing `assay_directories = c(".")` parameter

**Solution:**
```r
# Add assay_directories = c(".") to your function call
WPA_autoplot(
  assay_type = "Treatment",
  assay_directories = c("."),  # ← ADD THIS!
  Vehicle = "DMSO"
)
```

### Issue 2: Converted Files Are Empty

**Symptom:** CSV files created but only have 7-9 lines (just headers, no data)

**Cause:** Bug in early version of WPA_convert.R (column offsets were wrong)

**Solution:** Re-source the fixed script and re-convert:
```r
source("/path/to/WPA_plot/R/WPA_convert.R")
WPA_convert(input_file = "yourfile.csv", output_dir = "output/")
```

### Issue 3: "cannot open file" Error

**Symptom:** `Error: cannot open file './R/WPA_convert.R'`

**Cause:** Wrong working directory or incorrect relative path

**Solution:** Use absolute paths:
```r
source("/Users/yourname/Documents/WLSplot/WPA_plot/R/WPA_convert.R")
source("/Users/yourname/Documents/WLSplot/WPA_plot/R/WPA_autoplot.R")
```

## Complete Working Example

```r
# ============================================================================
# STEP 1: Load functions
# ============================================================================
source("/Users/yourname/Documents/WLSplot/WPA_plot/R/WPA_convert.R")
source("/Users/yourname/Documents/WLSplot/WPA_plot/R/WPA_autoplot.R")

# ============================================================================
# STEP 2: Load required libraries
# ============================================================================
library(ggplot2)
library(svglite)
library(RColorBrewer)
library(survival)
library(ggfortify)
library(ggtext)
library(scales)

# ============================================================================
# STEP 3: Convert raw paralysis data
# ============================================================================
WPA_convert(
  input_file = "/Users/yourname/Downloads/Paralysis_Data.csv",
  output_dir = "/Users/yourname/Downloads/WPA_analysis",
  worm_strain = "",  # Leave blank or specify
  bacteria = ""      # Leave blank or specify
)

# Should see output like:
# Reading input file: ...
# Found 21 time points: 20, 28, 45, 56, ...
# Found conditions: DMSO, mupi-0.6, mupi-0.8, mupi-1.0, mupi-1.2
# Processing condition: DMSO
# Created: WPA-date_filename_DMSO.csv
# ...
# Conversion complete!

# ============================================================================
# STEP 4: Set working directory
# ============================================================================
setwd("/Users/yourname/Downloads/WPA_analysis")

# Verify files exist
list.files(pattern = "*.csv")

# ============================================================================
# STEP 5: Create plots
# ============================================================================
WPA_autoplot(
  assay_type = "Treatment",
  assay_directories = c("."),  # CRITICAL: Use "." for current directory
  plot_individual_assays_to_control = TRUE,
  Vehicle = "DMSO",
  document_researchers = FALSE,
  Temperature = FALSE
)

# Should see output like:
# [1] "Analyzing ."
# Processing files...
# Completed with no errors

# ============================================================================
# STEP 6: Check output
# ============================================================================
list.files("plots")   # Should show .svg files
list.files("stats")   # Should show .csv files
```

## Expected Output Files

After successful run:

```
WPA_analysis/
├── WPA-date_file_DMSO.csv
├── WPA-date_file_mupi06.csv
├── WPA-date_file_mupi08.csv
├── WPA-date_file_mupi10.csv
├── WPA-date_file_mupi12.csv
├── plots/
│   ├── WPA_analysis.svg                    ← Main combined plot
│   ├── SIG-WPA_analysis-1.svg              ← First significant comparison
│   └── SIG-WPA_analysis-2.svg              ← Second significant comparison
└── stats/
    ├── condition1.csv                      ← Log-rank test results
    └── condition2.csv
```

## Verification Checklist

Before plotting, verify:
- [ ] Functions are loaded (`WPA_convert` and `WPA_autoplot` exist)
- [ ] Libraries are loaded (no errors from `library()` calls)
- [ ] Working directory is correct (`getwd()`)
- [ ] CSV files exist (`list.files(pattern = "*.csv")`)
- [ ] CSV files have data (open one and check - should be 15+ rows)
- [ ] You included `assay_directories = c(".")` in your function call

## Quick Debug Commands

```r
# Check current directory
getwd()

# List CSV files
list.files(pattern = "*.csv")

# Check if function exists
exists("WPA_autoplot")

# Check file contents
head(read.csv("WPA-date_file_DMSO.csv"), 20)

# Check file size (should be > 1KB if it has data)
file.info("WPA-date_file_DMSO.csv")$size
```

## Getting Help

If issues persist:
1. Check console output for error messages
2. Verify file paths are correct (use absolute paths)
3. Ensure CSV files have actual data rows (not just headers)
4. Make sure control condition name matches exactly (case-sensitive)
5. Check that you specified `assay_directories = c(".")` if files are in current directory

## Version Notes

- **v1.0** - Initial release
- **v1.1** - Fixed column offset bug in WPA_convert (empty files issue)
- **v1.2** - Documentation updates for assay_directories parameter

