# THZ spectral feature extraction and differential analysis

This repository contains R scripts for extracting features from S11 spectra and quantifying spectral changes relative to a baseline measurement.

## 1. System requirements

### Software dependencies

The analysis requires R and the following R packages:

| Software | Tested version |
| --- | --- |
| Operating system | [Windows 11 25H2] |
| R | [v4.5.2] |
| readxl | [v1.4.5] |
| ggplot2 | [v4.0.1] |
| ggsci | [v5.0.0] |
| dplyr | [v1.1.4] |

The scripts use standard CPU-based computations and do not explicitly require a GPU or other specialized computational hardware. The analysis operates on previously acquired S11 measurements and does not require connection to a measurement instrument.

## 2. Installation guide

Install R from https://cran.r-project.org/ and install the required packages in an R session:

```r
install.packages(c("readxl", "ggplot2", "ggsci", "dplyr"))
```

No compilation or installation of the analysis scripts themselves is required. Download and extract the code archive into a local directory.

Typical installation time on a standard desktop computer: [10 minutes]. Installation time depends on network speed and whether package dependencies are already installed.

## 3. Demo

### Files

- `THZ_analysis.R`: functions for reading Excel workbooks, extracting spectral features and calculating baseline-relative differences.
- `run_THZ_analysis.R`: example workflow for batch analysis and time-course visualization.
- `Dab.xlsx`: demonstration input workbook (to be included by the authors).

### Running the demo

Place the two R scripts and the example workbook in the same directory. Open an R session in that directory (or use `setwd()` to change the working directory), and run:

```r
source("run_THZ_analysis.R")
```

Alternatively, from a terminal in that directory:

```bash
Rscript run_THZ_analysis.R
```

### Expected output

The supplied scripts generate `result_df`, a data frame containing one row per post-baseline spectrum for each worksheet, with the worksheet name stored in `sample`. The main script also constructs `merged_dt`, which contains baseline-relative minimum S11 changes and time-point information for visualization.

The visualization shows `valley_min_dB_diff` at time points 0, 6, 12 and 24 for each sample or treatment group. The baseline difference is set to zero. The current plotting script uses 25 predefined colors and shapes.

The original main script defines a CSV filename but does not explicitly export the data or save the plot. To save the results in an interactive R session after running the script:

```r
write.csv(result_df, "result_Dab.csv", row.names = FALSE)
ggplot2::ggsave("THZ_timecourse.pdf", plot = ggplot2::last_plot(),
                width = 10, height = 7)
```

For explicit, reproducible file output in non-interactive mode, assign the ggplot expression to `p` in the main script and append `print(p)` and `ggplot2::ggsave("THZ_timecourse.pdf", plot = p, width = 10, height = 7)`. Add the `write.csv()` call after `result_df` is calculated.

Expected runtime on a standard desktop computer: [1 minutes].

## 4. Instructions for use

### Input format

Supply an Excel workbook (`.xlsx`) with one worksheet per sample or treatment group. Worksheet names are retained as sample identifiers. For the provided time-course plotting workflow, each worksheet must contain exactly four S11 measurement columns in addition to the frequency column, in this order:

| Column | Contents |
| --- | --- |
| 1 | Frequency in Hz; header must be `Freq(Hz)` |
| 2 | Baseline S11 values (dB) |
| 3 | S11 values at time point 6 (dB) |
| 4 | S11 values at time point 12 (dB) |
| 5 | S11 values at time point 24 (dB) |

The time-point units should follow the experimental protocol. Frequency values should be numeric, strictly increasing and preferably uniformly spaced. All spectra within a worksheet must use the same frequency grid. Avoid missing or nonnumeric measurement values. The code omits rows containing missing values before numeric conversion. 

### Analysis of a new workbook

Change `path` and `out_names` in `run_THZ_analysis.R` to the desired input and output filenames. The underlying functions can also be run separately:

```r
source("THZ_analysis.R")
data <- multiplesheets("your_data.xlsx")
result_df <- loop_over_data(data, keyword = "")
write.csv(result_df, "your_results.csv", row.names = FALSE)
```

An empty `keyword` processes all worksheets. A nonempty keyword is interpreted as a regular expression for filtering worksheet names. The core analysis accepts one or more post-baseline spectra per worksheet.


