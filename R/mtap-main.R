#' Execute MTaP analysis
#'
#' This is the main analysis function of the MTaP package, coordinating the entire analysis process:
#' 1. Read and validate data
#' 2. Detect taxonomy levels
#' 3. Merge and process data
#' 4. Generate abundance tables and reports
#'
#' @param config MTaP configuration object created by `mtap_config()`
#' @param interactive Whether to run in interactive mode, default is FALSE
#'
#' @return Returns a list containing analysis results (invisible) with the following elements:
#'   \itemize{
#'     \item \code{config}: Configuration used
#'     \item \code{otu_data}: OTU data
#'     \item \code{tax_data}: Taxonomy data
#'     \item \code{merged_data}: Merged data
#'     \item \code{taxonomy_levels}: Taxonomy levels used
#'     \item \code{abundance_tables}: Abundance tables for each level
#'     \item \code{summary_file}: Summary report file path
#'   }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Basic usage
#' config <- mtap_config("otu_table.csv", "taxonomy_table.csv")
#' result <- mtap_analyze(config)
#'
#' # Specify taxonomy hierarchy
#' config <- mtap_config("otu.csv", "tax.csv",
#'                      taxonomy_hierarchy = c("Phylum", "Class"))
#' result <- mtap_analyze(config)
#' }
mtap_analyze <- function(config, interactive = FALSE) {
  # Validate configuration
  mtap_validate_config(config)

  cat("================================\n")
  cat("Starting MTaP analysis\n")
  cat("================================\n")

  # 1. Read data
  cat("\n[1/5] Reading data\n")
  otu_data <- mtap_read_otu(config$otu_file)
  tax_data <- mtap_read_taxonomy(config$tax_file)

  # Validate data compatibility
  mtap_validate_data(otu_data, tax_data)

  # 2. Detect taxonomy levels
  cat("\n[2/5] Processing taxonomy levels\n")
  taxonomy_levels <- mtap_detect_levels(tax_data, config$taxonomy_hierarchy)

  # 3. Merge and process data
  cat("\n[3/5] Merging and processing data\n")
  merged_data <- mtap_merge_data(otu_data, tax_data, taxonomy_levels)
  merged_data <- mtap_fill_missing(merged_data, taxonomy_levels)

  # 4. Generate abundance tables
  cat("\n[4/5] Generating output files\n")
  abundance_tables <- mtap_generate_abundance(
    merged_data, taxonomy_levels, config$output_prefix
  )

  # 5. Generate summary report
  summary_file <- mtap_generate_summary(
    otu_data, merged_data, taxonomy_levels, config$output_prefix
  )

  # Build result list
  result <- list(
    config = config,
    otu_data = otu_data,
    tax_data = tax_data,
    merged_data = merged_data,
    taxonomy_levels = taxonomy_levels,
    abundance_tables = abundance_tables,
    summary_file = summary_file,
    output_files = list(
      abundance = sapply(taxonomy_levels, function(level) {
        paste0(config$output_prefix, "_", tolower(level), ".csv")
      }),
      summary = summary_file
    )
  )

  class(result) <- c("mtap_result", "list")

  cat("\n================================\n")
  cat("MTaP analysis completed!\n")
  cat("================================\n")

  # Display generated files
  cat("\nGenerated files:\n")
  for (level in taxonomy_levels) {
    file <- paste0(config$output_prefix, "_", tolower(level), ".csv")
    if (file.exists(file)) {
      cat(sprintf("  * %s\n", basename(file)))
    }
  }
  cat(sprintf("  * %s_summary.txt\n", config$output_prefix))

  if (interactive) {
    cat("\nAnalysis results saved to current working directory.\n")
    cat("Use `print(result)` to view result summary.\n")
  }

  return(invisible(result))
}

#' Quick MTaP analysis
#'
#' Simplified version of MTaP analysis function, directly accepting file path parameters.
#'
#' @param otu_file OTU table file path
#' @param tax_file Taxonomy table file path
#' @param ... Additional parameters passed to `mtap_config()`
#'
#' @return Returns analysis results (same as `mtap_analyze()`)
#' @export
#'
#' @examples
#' \dontrun{
#' # Quick analysis
#' result <- mtap_quick("otu.csv", "tax.csv")
#'
#' # Specify output prefix
#' result <- mtap_quick("otu.csv", "tax.csv",
#'                     output_prefix = "my_result")
#' }
mtap_quick <- function(otu_file, tax_file, ...) {
  config <- mtap_config(otu_file, tax_file, ...)
  mtap_analyze(config)
}

#' Print MTaP analysis results
#'
#' @param x mtap_result object
#' @param ... Other parameters passed to print
#'
#' @export
#' @method print mtap_result
print.mtap_result <- function(x, ...) {
  cat("MTaP Analysis Result Summary\n")
  cat("============================\n\n")

  cat("Analysis Configuration:\n")
  print(x$config)
  cat("\n")

  cat("Data Statistics:\n")
  cat(sprintf("  OTU count: %d\n", nrow(x$otu_data)))
  cat(sprintf("  Sample count: %d\n", ncol(x$otu_data) - 1))
  cat(sprintf("  Taxonomy levels: %s\n",
              paste(x$taxonomy_levels, collapse = " -> ")))
  cat("\n")

  cat("Generated Files:\n")
  for (level in x$taxonomy_levels) {
    file <- paste0(x$config$output_prefix, "_", tolower(level), ".csv")
    if (file.exists(file)) {
      file_size <- file.info(file)$size
      cat(sprintf("  * %s (%s)\n",
                  basename(file),
                  format_file_size(file_size)))
    }
  }
  if (file.exists(x$summary_file)) {
    file_size <- file.info(x$summary_file)$size
    cat(sprintf("  * %s (%s)\n",
                basename(x$summary_file),
                format_file_size(file_size)))
  }

  invisible(x)
}

#' Get help information
#'
#' Display usage help information for MTaP package.
#'
#' @export
#'
#' @examples
#' mtap_help()
mtap_help <- function() {
  cat("MTaP (Microbial Taxonomy Profiler) - Usage Help\n")
  cat("===============================================\n\n")

  cat("Main Functions:\n")
  cat("  * mtap_config()     - Create analysis configuration\n")
  cat("  * mtap_analyze()    - Execute complete analysis\n")
  cat("  * mtap_quick()      - Quick analysis (one-step)\n")
  cat("  * mtap_cli()        - Command line interface\n\n")

  cat("Data Reading Functions:\n")
  cat("  * mtap_read_otu()       - Read OTU table\n")
  cat("  * mtap_read_taxonomy()  - Read taxonomy table\n")
  cat("  * mtap_detect_levels()  - Detect taxonomy levels\n\n")

  cat("Data Processing Functions:\n")
  cat("  * mtap_merge_data()     - Merge data\n")
  cat("  * mtap_fill_missing()   - Fill missing values\n")
  cat("  * mtap_aggregate()      - Aggregate abundance\n\n")

  cat("Utility Functions:\n")
  cat("  * mtap_validate_config() - Validate configuration\n")
  cat("  * mtap_validate_data()   - Validate data\n")
  cat("  * mtap_help()            - Display this help information\n\n")

  cat("Usage Examples:\n")
  cat("  # Basic analysis\n")
  cat("  config <- mtap_config(\"otu.csv\", \"tax.csv\")\n")
  cat("  result <- mtap_analyze(config)\n\n")

  cat("  # Quick analysis\n")
  cat("  result <- mtap_quick(\"otu.csv\", \"tax.csv\", \n")
  cat("                      output_prefix = \"my_result\")\n\n")

  cat("  # Command line usage\n")
  cat("  # Rscript -e \"MTaP::mtap_cli()\" otu.csv tax.csv output\n")

  invisible(NULL)
}
