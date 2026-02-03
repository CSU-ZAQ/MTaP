#' MTaP command line interface
#'
#' Provides a command line interface compatible with the original script, supporting MTaP analysis from command line arguments.
#' This is an important feature to maintain compatibility with the original `otu_taxonomy_analysis5.R` script.
#'
#' @param args Command line argument vector, usually from `commandArgs(trailingOnly = TRUE)`
#'
#' @return Executes analysis and generates result files, does not return a value (for command line environments)
#' @export
#'
#' @examples
#' \dontrun{
#' # Call in R script
#' mtap_cli(c("otu.csv", "tax.csv", "output_prefix"))
#'
#' # Use in command line
#' # Rscript -e "MTaP::mtap_cli()" otu.csv tax.csv output
#' }
mtap_cli <- function(args = commandArgs(trailingOnly = TRUE)) {
  # Function to display usage instructions
  show_usage <- function() {
    cat("\n")
    cat("MTaP (Microbial Taxonomy Profiler) - Command Line Usage Instructions\n")
    cat("====================================================================\n")
    cat("\n")
    cat("Usage:\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" <otu_table> <taxonomy_table> [output_prefix] [taxonomy_hierarchy]\n")
    cat("\n")
    cat("Arguments:\n")
    cat("  otu_table:        OTU abundance table file path (CSV format, rows are OTUs, columns are samples)\n")
    cat("  taxonomy_table:   Species annotation table file path (CSV format, must contain OTU column and other taxonomy columns)\n")
    cat("  output_prefix:    Output file prefix (optional, default is 'mtap_result')\n")
    cat("  taxonomy_hierarchy: Taxonomy level order (optional, comma-separated, e.g., 'Phylum,Class,Order')\n")
    cat("                     If not specified, script will automatically detect all taxonomy columns\n")
    cat("\n")
    cat("Input File Format:\n")
    cat("  1. OTU Table:\n")
    cat("     - First column should be OTU ID (e.g., OTU_001, OTU_002, etc.)\n")
    cat("     - Remaining columns are sample names, values are abundance (integer or floating point)\n")
    cat("\n")
    cat("  2. Species Annotation Table:\n")
    cat("     - Must contain OTU column\n")
    cat("     - Can contain any number of taxonomy columns, such as Domain, Kingdom, Phylum, etc.\n")
    cat("     - Column names are case-insensitive, script will automatically match available taxonomy columns\n")
    cat("\n")
    cat("Output Files:\n")
    cat("  Corresponding CSV files will be generated based on available taxonomy columns, for example:\n")
    cat("    {output_prefix}_phylum.csv    (if Phylum column exists)\n")
    cat("    {output_prefix}_class.csv     (if Class column exists)\n")
    cat("    {output_prefix}_summary.txt   (summary report)\n")
    cat("\n")
    cat("Examples:\n")
    cat("  # Basic usage: auto-detect taxonomy columns\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" otu_table.csv taxonomy_table.csv\n")
    cat("\n")
    cat("  # Specify output prefix\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" otu_table.csv taxonomy_table.csv my_analysis\n")
    cat("\n")
    cat("  # Specify taxonomy hierarchy order\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" otu_table.csv taxonomy_table.csv my_analysis \"Phylum,Class,Order\"\n")
    cat("\n")
  }

  # Check number of arguments
  if (length(args) < 2) {
    show_usage()
    stop("Error: At least 2 arguments required (OTU table and taxonomy table)", call. = FALSE)
  }

  # Parse arguments
  otu_file <- args[1]
  tax_file <- args[2]

  output_prefix <- if (length(args) >= 3) {
    args[3]
  } else {
    "mtap_result"
  }

  taxonomy_hierarchy <- if (length(args) >= 4) {
    hierarchy <- unlist(strsplit(args[4], ","))
    trimws(hierarchy)  # Remove whitespace
  } else {
    NULL
  }

  # Build configuration
  config <- tryCatch({
    mtap_config(
      otu_file = otu_file,
      tax_file = tax_file,
      output_prefix = output_prefix,
      taxonomy_hierarchy = taxonomy_hierarchy
    )
  }, error = function(e) {
    cat(sprintf("Configuration error: %s\n", e$message))
    show_usage()
    quit(status = 1)
  })

  # Validate configuration
  tryCatch({
    mtap_validate_config(config)
  }, error = function(e) {
    cat(sprintf("Configuration validation failed: %s\n", e$message))
    quit(status = 1)
  })

  # Execute analysis
  tryCatch({
    result <- mtap_analyze(config, interactive = FALSE)

    cat("\n================================\n")
    cat("Command line analysis completed!\n")
    cat("================================\n")
    cat(sprintf("Output files saved to current directory with prefix: %s\n", output_prefix))
    cat("Use `Rscript -e \"MTaP::mtap_help()\"` to view detailed help\n")

    quit(status = 0)

  }, error = function(e) {
    cat(sprintf("\nError occurred during analysis: %s\n", e$message))
    cat("Please check input file formats and parameters.\n")
    show_usage()
    quit(status = 1)
  })
}

#' Main function compatible with original script
#'
#' Provides a main function fully compatible with the original script, facilitating migration from the original script.
#' This function is mainly for maintaining backward compatibility.
#'
#' @param test_mode Whether to use test mode, for testing in interactive environment
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Test in R interactive environment (simulating command line arguments)
#' main(test_mode = TRUE)
#' }
main <- function(test_mode = FALSE) {
  if (test_mode || interactive()) {
    cat("Running MTaP in interactive environment\n")
    cat("Use one of the following methods:\n")
    cat("  1. mtap_config() + mtap_analyze()\n")
    cat("  2. mtap_quick()\n")
    cat("  3. Set parameters and call main()\n")

    # Example configuration (same as test configuration in original script)
    example_config <- list(
      otu_file = "example_otu_table.csv",
      tax_file = "example_taxonomy_table.csv",
      output_prefix = "example",
      taxonomy_hierarchy = NULL
    )

    cat("\nExample configuration:\n")
    print(example_config)

    answer <- readline(prompt = "Run test using example configuration? (y/n): ")

    if (tolower(answer) == "y") {
      cat("Running test with example configuration...\n")
      # Check if example files exist
      if (file.exists(example_config$otu_file) &&
          file.exists(example_config$tax_file)) {
        config <- mtap_config(
          otu_file = example_config$otu_file,
          tax_file = example_config$tax_file,
          output_prefix = example_config$output_prefix,
          taxonomy_hierarchy = example_config$taxonomy_hierarchy
        )
        mtap_analyze(config, interactive = TRUE)
      } else {
        cat("Example files do not exist, please ensure the following files exist:\n")
        cat(sprintf("  * %s\n", example_config$otu_file))
        cat(sprintf("  * %s\n", example_config$tax_file))
      }
    }

  } else {
    # Command line mode
    mtap_cli()
  }
}

#' Display command line usage instructions
#'
#' Help function specifically designed for command line environment.
#'
#' @export
#'
#' @examples
#' # View in R
#' mtap_cli_help()
#'
#' # View in command line
#' # Rscript -e "MTaP::mtap_cli_help()"
mtap_cli_help <- function() {
  # Temporarily set args to trigger show_usage
  old_args <- commandArgs(trailingOnly = TRUE)

  # Create virtual environment to display help
  env <- new.env()
  env$show_usage <- function() {
    cat("\n")
    cat("MTaP Command Line Help - Quick Reference\n")
    cat("========================================\n")
    cat("\n")
    cat("Basic command:\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" otu.csv tax.csv output\n")
    cat("\n")
    cat("Common options:\n")
    cat("  --help, -h         Display this help information\n")
    cat("  --version, -v      Display version information\n")
    cat("  --test, -t         Run test\n")
    cat("\n")
    cat("Examples:\n")
    cat("  # Basic analysis\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" data/otu.csv data/tax.csv results/sample1\n")
    cat("\n")
    cat("  # Specify taxonomy hierarchy\n")
    cat("  Rscript -e \"MTaP::mtap_cli()\" otu.csv tax.csv output \"Phylum,Class,Order\"\n")
    cat("\n")
    cat("  # Batch processing script example\n")
    cat("  #!/bin/bash\n")
    cat("  for sample in sample{1..10}; do\n")
    cat("    Rscript -e \"MTaP::mtap_cli()\" \\\n")
    cat("      ${sample}_otu.csv \\\n")
    cat("      ${sample}_tax.csv \\\n")
    cat("      results/${sample}\n")
    cat("  done\n")
  }

  env$show_usage()

  invisible(NULL)
}

#' Compatibility wrapper function
#'
#' Provides wrapper functions compatible with original script function names, facilitating migration.
#'
#' @param ... Arguments passed to mtap_cli
#'
#' @export
ota_cli <- function(...) {
  .Deprecated("mtap_cli", package = "MTaP",
              msg = "ota_cli() has been renamed to mtap_cli(), please use mtap_cli()")
  mtap_cli(...)
}

#' Compatibility main function
#'
#' Provides main function wrapper compatible with original script function names.
#'
#' @param ... Arguments passed to main
#'
#' @export
ota_main <- function(...) {
  .Deprecated("main", package = "MTaP",
              msg = "ota_main() has been renamed to main(), please use main()")
  main(...)
}
