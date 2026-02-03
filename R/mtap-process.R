#' Merge OTU and taxonomy data
#'
#' Merge OTU abundance table with species taxonomy table, handling missing taxonomy information.
#'
#' @param otu_data OTU data (data.table)
#' @param tax_data Taxonomy data (data.table)
#' @param taxonomy_levels Taxonomy level order vector
#'
#' @return Returns merged data (data.table) containing OTU, sample data, and taxonomy information
#' @export
#'
#' @examples
#' \dontrun{
#' otu_data <- mtap_read_otu("otu.csv")
#' tax_data <- mtap_read_taxonomy("tax.csv")
#' levels <- mtap_detect_levels(tax_data)
#' merged <- mtap_merge_data(otu_data, tax_data, levels)
#' }
mtap_merge_data <- function(otu_data, tax_data, taxonomy_levels) {
  cat("Merging OTU and taxonomy data...\n")

  # Ensure both data tables have OTU column
  if (!"OTU" %in% names(otu_data)) {
    stop("OTU data missing OTU column")
  }
  if (!"OTU" %in% names(tax_data)) {
    stop("Taxonomy data missing OTU column")
  }

  # Merge data
  merged_data <- merge(
    otu_data,
    tax_data[, c("OTU", taxonomy_levels), with = FALSE],
    by = "OTU",
    all.x = TRUE
  )

  # Check if any OTUs have no taxonomy information at all
  first_level <- taxonomy_levels[1]
  completely_missing <- sum(is.na(merged_data[[first_level]]))

  if (completely_missing > 0) {
    warning(sprintf("%d OTUs have no taxonomy information and will be excluded",
                    completely_missing))
    merged_data <- merged_data[!is.na(merged_data[[first_level]]), ]
  }

  cat(sprintf("  Successfully merged: %d OTUs, %d columns\n",
              nrow(merged_data), ncol(merged_data)))

  return(merged_data)
}

#' Fill missing taxonomy information
#'
#' Fill missing values (NA or empty strings) in taxonomy information with "unclassified",
#' and optionally include parent-level classification information.
#'
#' @param data Merged data (data.table)
#' @param taxonomy_levels Taxonomy level order vector
#' @param include_parent Whether to include parent-level classification information in unclassified, default is TRUE
#'
#' @return Returns processed data (data.table)
#' @export
#'
#' @examples
#' \dontrun{
#' filled_data <- mtap_fill_missing(merged_data, c("Phylum", "Class", "Order"))
#' }
mtap_fill_missing <- function(data, taxonomy_levels,
                              include_parent = TRUE) {
  cat("Processing missing taxonomy information...\n")

  # Convert empty strings to NA for uniform processing
  for (level in taxonomy_levels) {
    data[[level]][data[[level]] == ""] <- NA
  }

  # Process missing values in hierarchical order
  for (i in seq_along(taxonomy_levels)) {
    current_level <- taxonomy_levels[i]
    missing_count <- sum(is.na(data[[current_level]]))

    if (missing_count > 0) {
      cat(sprintf("  Found %d missing values at %s level\n",
                  missing_count, current_level))

      for (j in 1:nrow(data)) {
        if (is.na(data[[current_level]][j])) {
          parent_info <- ""

          if (include_parent && i > 1) {
            parent_level <- taxonomy_levels[i-1]
            parent_value <- data[[parent_level]][j]

            if (!is.na(parent_value) && parent_value != "" &&
                !grepl("^unclassified", parent_value)) {
              parent_info <- paste0("_", parent_value)
            }
          }

          data[[current_level]][j] <- paste0("unclassified", parent_info)
        }
      }
    }
  }

  cat("* Missing value processing completed\n")
  return(data)
}

#' Aggregate abundance by taxonomy level
#'
#' Summarize sample abundance by specified taxonomy level.
#'
#' @param data Merged data (data.table)
#' @param level Taxonomy level (e.g., "Phylum", "Class")
#' @param sample_cols Sample column name vector
#'
#' @return Returns aggregated abundance table (data.table)
#' @export
#' @importFrom magrittr %>%
#' @importFrom rlang sym
#' @importFrom dplyr group_by summarise across ungroup
#' @importFrom dplyr all_of
#'
#' @examples
#' \dontrun{
#' sample_cols <- setdiff(names(otu_data), "OTU")
#' phylum_abundance <- mtap_aggregate(merged_data, "Phylum", sample_cols)
#' }
mtap_aggregate <- function(data, level, sample_cols) {
  # Use dplyr for aggregation
  aggregated <- data %>%
    dplyr::group_by(!!sym(level)) %>%
    dplyr::summarise(dplyr::across(
      dplyr::all_of(sample_cols),
      ~sum(.x, na.rm = TRUE)
    )) %>%
    dplyr::ungroup()

  # Sort by total abundance
  aggregated$Total <- rowSums(aggregated[, sample_cols], na.rm = TRUE)
  aggregated <- aggregated[order(-aggregated$Total), ]
  aggregated$Total <- NULL

  return(aggregated)
}

#' Generate abundance tables
#'
#' Generate abundance tables for all taxonomy levels and save as CSV files.
#'
#' @param data Processed data (data.table)
#' @param taxonomy_levels Taxonomy level order vector
#' @param output_prefix Output file prefix
#'
#' @return Returns list containing abundance tables for each level (invisible)
#' @export
#' @importFrom data.table fwrite
#'
#' @examples
#' \dontrun{
#' abundance_tables <- mtap_generate_abundance(
#'   data, c("Phylum", "Class"), "my_analysis"
#' )
#' }
mtap_generate_abundance <- function(data, taxonomy_levels,
                                    output_prefix = "mtap_result") {
  cat("Generating abundance tables...\n")

  # Get sample column names
  sample_cols <- setdiff(names(data),
                         c("OTU", taxonomy_levels))

  if (length(sample_cols) == 0) {
    stop("No sample columns found in data")
  }

  cat(sprintf("  Processing %d samples: %s\n",
              length(sample_cols),
              paste(sample_cols, collapse = ", ")))

  # Generate abundance tables for each taxonomy level
  abundance_tables <- list()

  for (level in taxonomy_levels) {
    cat(sprintf("  Generating %s level abundance table...\n", level))

    # Aggregate data
    level_table <- mtap_aggregate(data, level, sample_cols)

    # Save to CSV file
    output_file <- paste0(output_prefix, "_",
                          tolower(level), ".csv")
    data.table::fwrite(level_table, output_file)

    # Store in return list
    abundance_tables[[level]] <- level_table

    cat(sprintf("    Saved: %s (%d taxonomic units)\n",
                output_file, nrow(level_table)))
  }

  cat("* Abundance table generation completed\n")
  return(invisible(abundance_tables))
}

#' Generate summary report
#'
#' Generate summary report file for analysis process.
#'
#' @param otu_data OTU data
#' @param merged_data Merged data
#' @param taxonomy_levels Taxonomy level order vector
#' @param output_prefix Output file prefix
#'
#' @return Returns summary file path (invisible)
#' @export
#' @importFrom data.table fread
#'
#' @examples
#' \dontrun{
#' report_file <- mtap_generate_summary(
#'   otu_data, merged_data, c("Phylum", "Class"), "my_analysis"
#' )
#' }
mtap_generate_summary <- function(otu_data, merged_data,
                                  taxonomy_levels,
                                  output_prefix = "mtap_result") {
  cat("Generating summary report...\n")

  summary_file <- paste0(output_prefix, "_summary.txt")

  # Open file connection
  con <- file(summary_file, "w", encoding = "UTF-8")
  sink(con, type = "output")
  sink(con, type = "message")

  tryCatch({
    cat("MTaP Analysis Summary Report\n")
    cat("=============================\n\n")

    cat("Analysis Information\n")
    cat("--------------------\n")
    cat(sprintf("Analysis time: %s\n", date()))
    cat(sprintf("Output prefix: %s\n\n", output_prefix))

    cat("Data Statistics\n")
    cat("---------------\n")
    cat(sprintf("Total OTU count: %d\n", nrow(otu_data)))
    cat(sprintf("OTUs with taxonomy information: %d\n", nrow(merged_data)))
    cat(sprintf("OTUs missing taxonomy information: %d\n",
                nrow(otu_data) - nrow(merged_data)))

    # Get sample information
    sample_cols <- setdiff(names(otu_data), "OTU")
    cat(sprintf("Sample count: %d\n", length(sample_cols)))
    cat(sprintf("Sample names: %s\n\n",
                paste(sample_cols, collapse = ", ")))

    cat("Taxonomy Level Information\n")
    cat("--------------------------\n")
    cat(sprintf("Taxonomy level order: %s\n\n",
                paste(taxonomy_levels, collapse = " -> ")))

    cat("Unclassified OTU Statistics\n")
    cat("---------------------------\n")
    for (level in taxonomy_levels) {
      unclassified_count <- sum(
        grepl("^unclassified", merged_data[[level]], ignore.case = TRUE)
      )
      if (unclassified_count > 0) {
        cat(sprintf("%s level unclassified OTU count: %d\n",
                    level, unclassified_count))
      }
    }
    cat("\n")

    cat("Species Count by Taxonomy Level\n")
    cat("-------------------------------\n")
    for (level in taxonomy_levels) {
      output_file <- paste0(output_prefix, "_",
                            tolower(level), ".csv")
      if (file.exists(output_file)) {
        level_data <- data.table::fread(output_file)
        cat(sprintf("%s: %d taxonomic units\n",
                    level, nrow(level_data)))
      }
    }

    cat("\nGenerated Files\n")
    cat("---------------\n")
    for (level in taxonomy_levels) {
      output_file <- paste0(output_prefix, "_",
                            tolower(level), ".csv")
      if (file.exists(output_file)) {
        file_size <- file.info(output_file)$size
        cat(sprintf("%s (%s)\n",
                    basename(output_file),
                    format_file_size(file_size)))
      }
    }
    cat(sprintf("%s_summary.txt\n", output_prefix))

  }, finally = {
    # Restore output
    sink(type = "message")
    sink(type = "output")
    close(con)
  })

  cat(sprintf("  Summary report saved: %s\n", summary_file))
  return(invisible(summary_file))
}

#' Format file size
#' @keywords internal
format_file_size <- function(bytes) {
  units <- c("B", "KB", "MB", "GB")
  size <- bytes
  unit_index <- 1

  while (size >= 1024 && unit_index < length(units)) {
    size <- size / 1024
    unit_index <- unit_index + 1
  }

  return(sprintf("%.2f %s", size, units[unit_index]))
}
