#' Configure MTaP analysis parameters
#'
#' Create a configuration object for MTaP analysis, allowing flexible settings
#' for input files, output prefix, and taxonomy hierarchy order.
#'
#' @param otu_file OTU table file path (CSV format)
#' @param tax_file Taxonomy table file path (CSV format)
#' @param output_prefix Output file prefix, default is "mtap_result"
#' @param taxonomy_hierarchy Taxonomy hierarchy order vector, e.g., c("Phylum", "Class", "Order").
#'   If NULL, automatically detect levels from taxonomy table
#' @param ... Additional parameters reserved for future extensions
#'
#' @return Returns a list containing analysis parameters with the following elements:
#'   \itemize{
#'     \item \code{otu_file}: OTU table file path
#'     \item \code{tax_file}: Taxonomy table file path
#'     \item \code{output_prefix}: Output file prefix
#'     \item \code{taxonomy_hierarchy}: Taxonomy hierarchy order
#'   }
#'
#' @export
#'
#' @examples
#' # basic usage
#' config <- mtap_config("otu_table.csv", "taxonomy_table.csv")
#'
#' # Specify output prefix
#' config <- mtap_config("otu_table.csv", "taxonomy_table.csv",
#'                      output_prefix = "my_analysis")
#'
#' # Specify taxonomy level order
#' config <- mtap_config("otu_table.csv", "taxonomy_table.csv",
#'                      taxonomy_hierarchy = c("Phylum", "Class", "Order"))
#'
#' # Use sample data
#' otu_file <- system.file("extdata", "example_otu_table.csv",
#'                        package = "MTaP", mustWork = TRUE)
#' tax_file <- system.file("extdata", "example_taxonomy_table.csv",
#'                        package = "MTaP", mustWork = TRUE)
#' config <- mtap_config(otu_file, tax_file)
mtap_config <- function(otu_file, tax_file,
                       output_prefix = "mtap_result",
                       taxonomy_hierarchy = NULL, ...) {

  # Basic validation
  if (missing(otu_file) || missing(tax_file)) {
    stop("Both otu_file and tax_file parameters are required")
  }

  # Build configuration list
  config <- list(
    otu_file = normalizePath(otu_file, mustWork = FALSE),
    tax_file = normalizePath(tax_file, mustWork = FALSE),
    output_prefix = output_prefix,
    taxonomy_hierarchy = taxonomy_hierarchy
  )

  # Add extra parameters
  extra_args <- list(...)
  if (length(extra_args) > 0) {
    config <- c(config, extra_args)
  }

  # Set configuration class
  class(config) <- c("mtap_config", "list")

  return(config)
}

#' Print MTaP configuration object
#'
#' @param x mtap_config object
#' @param ... Other parameters passed to print
#'
#' @export
#' @method print mtap_config
print.mtap_config <- function(x, ...) {
  cat("MTaP Analysis Configuration:\n")
  cat("============================\n")
  cat(sprintf("OTU table file: %s\n", x$otu_file))
  cat(sprintf("Taxonomy table file: %s\n", x$tax_file))
  cat(sprintf("Output prefix: %s\n", x$output_prefix))

  if (!is.null(x$taxonomy_hierarchy)) {
    cat(sprintf("Taxonomy hierarchy: %s\n",
                paste(x$taxonomy_hierarchy, collapse = " -> ")))
  } else {
    cat("Taxonomy hierarchy: Auto-detection\n")
  }

  # Show extra parameters
  extra_params <- setdiff(names(x),
                         c("otu_file", "tax_file", "output_prefix",
                           "taxonomy_hierarchy"))
  if (length(extra_params) > 0) {
    cat("Additional parameters:\n")
    for (param in extra_params) {
      cat(sprintf("  %s: %s\n", param, toString(x[[param]])))
    }
  }

  invisible(x)
}

#' Validate MTaP configuration
#'
#' Validate the effectiveness of configuration parameters, check file existence, etc.
#'
#' @param config mtap_config object
#'
#' @return Returns TRUE if validation passes, otherwise throws an error
#'
#' @export
#'
#' @examples
#' \dontrun{
#' config <- mtap_config("otu.csv", "tax.csv")
#' mtap_validate_config(config)
#' }
mtap_validate_config <- function(config) {
  if (!inherits(config, "mtap_config")) {
    stop("config must be a mtap_config object")
  }

  # Check file existence
  if (!file.exists(config$otu_file)) {
    stop(sprintf("OTU table file does not exist: %s", config$otu_file))
  }

  if (!file.exists(config$tax_file)) {
    stop(sprintf("Taxonomy table file does not exist: %s", config$tax_file))
  }

  # Check if output prefix is valid
  if (!is.character(config$output_prefix) ||
      length(config$output_prefix) != 1 ||
      nchar(config$output_prefix) == 0) {
    stop("output_prefix must be a non-empty string")
  }

  # Check taxonomy hierarchy (if provided)
  if (!is.null(config$taxonomy_hierarchy)) {
    if (!is.character(config$taxonomy_hierarchy)) {
      stop("taxonomy_hierarchy must be a character vector")
    }
    if (any(nchar(config$taxonomy_hierarchy) == 0)) {
      stop("taxonomy_hierarchy cannot contain empty strings")
    }
  }

  cat("* Configuration validation passed\n")
  return(invisible(TRUE))
}
