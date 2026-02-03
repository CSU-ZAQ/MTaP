# MTaP - Multi-level Taxonomy Profiler

[![R](https://img.shields.io/badge/R-%23276DC3.svg?style=for-the-badge&logo=r&logoColor=white)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**MTaP** is an R package for 16S rRNA sequencing data analysis, specifically designed to process OTU tables and species taxonomy tables, generating multi-level species abundance tables.

## Installation

### Install from GitHub (development version)

```r
# Install devtools (if not already installed)
install.packages("devtools")

# Install MTaP from GitHub
devtools::install_github("CSU-ZAQ/MTaP")
```

### Install from local source

```r
devtools::install_local("path/to/MTaP")
```

## Quick Start

### Method 1: Using configuration object (recommended)

```r
library(MTaP)

# Create configuration
config <- mtap_config(
  otu_file = "data/otu_table.csv",
  tax_file = "data/taxonomy_table.csv",
  output_prefix = "my_analysis",
  taxonomy_hierarchy = c("Phylum", "Class", "Order")  # Optional
)

# Execute analysis
result <- mtap_analyze(config)

# View results
print(result)
```

### Method 2: Quick analysis

```r
# One-step completion
result <- mtap_quick("otu_table.csv", "taxonomy_table.csv",
                     output_prefix = "quick_result")
```

### Method 3: Command line usage

```bash
# Basic usage
Rscript -e "MTaP::mtap_cli()" otu_table.csv taxonomy_table.csv

# Specify output prefix
Rscript -e "MTaP::mtap_cli()" otu_table.csv taxonomy_table.csv my_output

# Specify taxonomy hierarchy
Rscript -e "MTaP::mtap_cli()" otu_table.csv taxonomy_table.csv output "Phylum,Class,Order"
```

## Main Functions

### Core Functions

| Function | Description |
|----------|-------------|
| `mtap_config()` | Create analysis configuration object |
| `mtap_analyze()` | Execute complete analysis workflow |
| `mtap_quick()` | Quick analysis (one-step completion) |
| `mtap_cli()` | Command line interface (compatible with original script) |

### Data Reading Functions

| Function | Description |
|----------|-------------|
| `mtap_read_otu()` | Read OTU table |
| `mtap_read_taxonomy()` | Read taxonomy table |
| `mtap_detect_levels()` | Detect taxonomy levels |

### Data Processing Functions

| Function | Description |
|----------|-------------|
| `mtap_merge_data()` | Merge OTU and taxonomy data |
| `mtap_fill_missing()` | Fill missing taxonomy information |
| `mtap_aggregate()` | Aggregate abundance by taxonomy level |

### Utility Functions

| Function | Description |
|----------|-------------|
| `mtap_validate_config()` | Validate configuration |
| `mtap_validate_data()` | Validate data compatibility |
| `mtap_help()` | Display help information |

## Output Files

After analysis completion, the following files will be generated:

```
my_analysis_phylum.csv     # Phylum level abundance table
my_analysis_class.csv      # Class level abundance table
my_analysis_order.csv      # Order level abundance table
my_analysis_family.csv     # Family level abundance table
my_analysis_genus.csv      # Genus level abundance table
my_analysis_species.csv    # Species level abundance table
my_analysis_summary.txt    # Analysis summary report
```

## Example Data

The package contains example data for direct testing:

```r
library(MTaP)

# Get example file paths
otu_file <- system.file("extdata", "example_otu_table.csv",
                       package = "MTaP", mustWork = TRUE)
tax_file <- system.file("extdata", "example_taxonomy_table.csv",
                       package = "MTaP", mustWork = TRUE)

# Run analysis using example data
config <- mtap_config(otu_file, tax_file, output_prefix = "example_run")
result <- mtap_analyze(config)
```

## Migration from Original Script

If you previously used the `otu_taxonomy_analysis5.R` script (author's previously written processing script), migrating to MTaP package is very simple:

### Original script method:

```r
# Test code in original script
args <- c("example_otu_table.csv", "example_taxonomy_table.csv", "example")
# ... run main function
```

### MTaP package method:

```r
library(MTaP)

# Method 1: Use configuration (recommended)
config <- mtap_config("example_otu_table.csv",
                     "example_taxonomy_table.csv",
                     "example")
result <- mtap_analyze(config)

# Method 2: Maintain original script compatibility
main(test_mode = TRUE)  # Interactive testing
# or
mtap_cli(c("example_otu_table.csv", "example_taxonomy_table.csv", "example"))
```

## Batch Processing

MTaP is well-suited for batch processing multiple datasets:

```r
# Define datasets to process
datasets <- list(
  list(name = "sample1", otu = "sample1_otu.csv", tax = "sample1_tax.csv"),
  list(name = "sample2", otu = "sample2_otu.csv", tax = "sample2_tax.csv"),
  list(name = "sample3", otu = "sample3_otu.csv", tax = "sample3_tax.csv")
)

# Batch processing
results <- list()
for (ds in datasets) {
  cat(sprintf("Processing sample: %s\n", ds$name))
  config <- mtap_config(ds$otu, ds$tax, output_prefix = ds$name)
  results[[ds$name]] <- mtap_analyze(config)
}
```

## Linux Command Line Usage

MTaP is fully compatible with Linux systems and can be used from the command line. Here's how to use it on Linux:

### 1. Prerequisites

First, ensure R is installed on your Linux system:

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install r-base r-base-dev

# CentOS/RHEL/Fedora
sudo yum install R R-devel  # or sudo dnf install R R-devel

# Check R installation
R --version
```

### 2. Install MTaP on Linux

```bash
# Method 1: Install from GitHub
Rscript -e "install.packages('devtools')"
Rscript -e "devtools::install_github('CSU-ZAQ/MTaP')"

# Method 2: Install from local source
Rscript -e "devtools::install_local('/path/to/MTaP')"

# Verify installation
Rscript -e "library(MTaP); mtap_help()"
```

### 3. Basic Command Line Usage

```bash
# Basic syntax
Rscript -e "MTaP::mtap_cli()" <otu_table> <taxonomy_table> [output_prefix] [taxonomy_hierarchy]

# Example 1: Basic analysis
Rscript -e "MTaP::mtap_cli()" data/otu_table.csv data/taxonomy_table.csv

# Example 2: Specify output prefix
Rscript -e "MTaP::mtap_cli()" otu.csv tax.csv my_analysis

# Example 3: Specify taxonomy hierarchy
Rscript -e "MTaP::mtap_cli()" otu.csv tax.csv output "Phylum,Class,Order,Family,Genus,Species"
```

### 4. Advanced Linux Usage

#### Using absolute paths:
```bash
Rscript -e "MTaP::mtap_cli()" \
  /home/user/data/otu_table.csv \
  /home/user/data/taxonomy_table.csv \
  /home/user/results/my_analysis
```

#### Using wildcards for batch processing:
```bash
for otu_file in data/*_otu.csv; do
  tax_file="${otu_file/_otu.csv/_tax.csv}"
  prefix="results/$(basename ${otu_file%_otu.csv})"
  
  echo "Processing: $(basename $otu_file)"
  Rscript -e "MTaP::mtap_cli()" "$otu_file" "$tax_file" "$prefix"
done
```

#### Redirect output to log file:
```bash
Rscript -e "MTaP::mtap_cli()" otu.csv tax.csv output 2>&1 | tee analysis.log
```

### 5. Linux System Integration

Create an alias for easier access:
```bash
# Add to ~/.bashrc or ~/.bash_profile
alias mtap='Rscript -e "MTaP::mtap_cli()"'

# Then use like:
mtap otu.csv tax.csv my_results
```

Create a standalone script:
```bash
#!/bin/bash
# mtap_analyze.sh
# Usage: ./mtap_analyze.sh <otu_file> <tax_file> <output_prefix>

if [ $# -lt 2 ]; then
    echo "Usage: $0 <otu_file> <tax_file> [output_prefix]"
    echo "Example: $0 otu.csv tax.csv my_analysis"
    exit 1
fi

OTU_FILE="$1"
TAX_FILE="$2"
OUTPUT_PREFIX="${3:-mtap_result}"

echo "Starting MTaP analysis..."
echo "OTU file: $OTU_FILE"
echo "Taxonomy file: $TAX_FILE"
echo "Output prefix: $OUTPUT_PREFIX"

Rscript -e "MTaP::mtap_cli()" "$OTU_FILE" "$TAX_FILE" "$OUTPUT_PREFIX"

if [ $? -eq 0 ]; then
    echo "Analysis completed successfully!"
    echo "Output files:"
    ls -lh ${OUTPUT_PREFIX}_*.csv ${OUTPUT_PREFIX}_summary.txt 2>/dev/null || echo "No output files found"
else
    echo "Analysis failed!"
    exit 1
fi
```

### 6. Troubleshooting on Linux

#### Rscript not found:
```bash
# Find Rscript location
which Rscript
# or
find /usr -name "Rscript" 2>/dev/null

# If not found, reinstall R
sudo apt-get install --reinstall r-base-core
```

#### Permission issues:
```bash
# Make the script executable
chmod +x mtap_analyze.sh

# Run with proper permissions
./mtap_analyze.sh otu.csv tax.csv results
```

#### Package installation issues:
```bash
# Install dependencies first
Rscript -e "install.packages(c('data.table', 'dplyr', 'tidyr'))"

# Install with dependencies
Rscript -e "devtools::install_github('CSU-ZAQ/MTaP', dependencies=TRUE)"
```

## Command Line Batch Processing Script

Create Bash script for batch processing:

```bash
#!/bin/bash
# process_all.sh

SAMPLES=("sample1" "sample2" "sample3" "sample4")

for SAMPLE in "${SAMPLES[@]}"; do
  echo "Processing sample: $SAMPLE"
  Rscript -e "MTaP::mtap_cli()" \
    "${SAMPLE}_otu.csv" \
    "${SAMPLE}_tax.csv" \
    "results/${SAMPLE}"
done

echo "Batch processing completed!"
```

## Troubleshooting

### Common Issues

1. **File Not Found Error**
   ```r
   # Check file path
   file.exists("otu_table.csv")
   # Use absolute path
   config <- mtap_config("/full/path/to/otu.csv", "/full/path/to/tax.csv")
   ```

2. **Encoding Issues**
   ```r
   # Set UTF-8 encoding
   options(encoding = "UTF-8")
   ```

3. **Package Dependency Issues**
   ```r
   # Install dependency packages
   install.packages(c("data.table", "dplyr", "tidyr"))
   ```

### Getting Help

```r
# View package help
mtap_help()

# View specific function help
?mtap_config
?mtap_analyze

# Command line help
mtap_cli_help()
```

## Development

### Project Structure

```
MTaP/
├── DESCRIPTION          # Package metadata
├── NAMESPACE           # Namespace
├── R/                  # R source code
│   ├── mtap-config.R   # Parameter configuration
│   ├── mtap-main.R     # Main analysis functions
│   ├── mtap-io.R       # Data input/output
│   ├── mtap-process.R  # Data processing
│   └── mtap-cli.R      # Command line interface
├── inst/extdata/       # Example data
├── man/                # Documentation
├── tests/              # Tests
└── vignettes/          # Tutorials
```

### Running Tests

```r
# Load package for development
devtools::load_all()

# Run tests
devtools::test()

# Check package
devtools::check()
```

## License

MIT License - See [LICENSE](LICENSE) file for details.

## Contributing

Welcome to contribute to MTaP!

1. Fork this repository: [github.com/CSU-ZAQ/MTaP](https://github.com/CSU-ZAQ/MTaP)
2. Create a feature branch (`bash
   git checkout -b fix/issue-123   # Fix issue
   # or
   git checkout -b feature/new-function   # New feature
   # or
   git checkout -b docs/update-readme    # Documentation update`)
3. Commit your changes (`git commit -m "feat: Add data preprocessing functionality"
   # or
   git commit -m "fix: Fix xxx error"
   # or
   git commit -m "docs: Update usage examples"`)
4. Push to the branch (`git push origin fix/issue-123`)
5. Open a Pull Request
   Go to CSU-ZAQ/MTaP
   Click "New Pull Request"
   Select your branch
   Describe the changes and their purpose

---

**MTaP** - Making microbial taxonomy analysis simpler and more flexible!