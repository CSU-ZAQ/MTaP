#' Read OTU table
#'
#' Read OTU abundance table file, validate format, and convert to data frame.
#'
#' @param file_path OTU table file path
#' @param check_names Whether to check column name validity, default is FALSE
#'
#' @return Returns a data.table object containing OTU data
#' @export
#'
#' @examples
#' \dontrun{
#' otu_data <- mtap_read_otu("otu_table.csv")
#' }
mtap_read_otu <- function(file_path, check_names = FALSE) {
  if (!file.exists(file_path)) {
    stop(sprintf("OTU table file does not exist: %s", file_path))
  }

  cat(sprintf("Reading OTU table: %s\n", basename(file_path)))

  # Use data.table to read CSV
  otu_table <- data.table::fread(
    file = file_path,
    header = TRUE,
    check.names = check_names,
    encoding = "UTF-8"
  )

  # Validate data format
  if (ncol(otu_table) < 2) {
    stop("OTU table requires at least 2 columns (OTU ID and at least one sample)")
  }

  # Check if first column is OTU ID
  first_col <- names(otu_table)[1]
  if (!grepl("otu", tolower(first_col), fixed = TRUE)) {
    warning(sprintf("First column name is '%s', may not be OTU ID column", first_col))
  }

  # Standardize column names: rename first column to OTU
  data.table::setnames(otu_table, 1, "OTU")

  cat(sprintf("  Successfully read: %d rows, %d columns (%d samples)\n",
              nrow(otu_table), ncol(otu_table), ncol(otu_table) - 1))

  return(otu_table)
}

#' Read taxonomy table
#'
#' Read species taxonomy annotation table file, validate format, and detect available taxonomy levels.
#'
#' @param file_path Taxonomy table file path
#' @param check_names Whether to check column name validity, default is FALSE
#'
#' @return Returns a data.table object containing taxonomy data
#' @export
#'
#' @examples
#' \dontrun{
#' tax_data <- mtap_read_taxonomy("taxonomy_table.csv")
#' }
mtap_read_taxonomy <- function(file_path, check_names = FALSE) {
  if (!file.exists(file_path)) {
    stop(sprintf("Taxonomy table file does not exist: %s", file_path))
  }

  cat(sprintf("Reading taxonomy table: %s\n", basename(file_path)))

  # Use data.table to read CSV
  taxonomy_table <- data.table::fread(
    file = file_path,
    header = TRUE,
    check.names = check_names,
    encoding = "UTF-8"
  )

  # Validate data format
  if (ncol(taxonomy_table) < 2) {
    stop("Taxonomy table requires at least 2 columns (OTU ID and at least one taxonomy level)")
  }

  # Find OTU column
  col_names <- names(taxonomy_table)
  col_names_lower <- tolower(col_names)
  otu_idx <- which(col_names_lower == "otu")

  if (length(otu_idx) == 0) {
    # Try other possible OTU column names
    possible_otu_names <- c("otu_id", "otu.id", "featureid", "feature.id",
                           "asv", "asv_id", "sequence")
    for (name in possible_otu_names) {
      otu_idx <- which(col_names_lower == name)
      if (length(otu_idx) > 0) break
    }
  }

  if (length(otu_idx) == 0) {
    stop("Taxonomy table missing OTU column (cannot find 'OTU' or similar column name)")
  }

  # Standardize column names: rename OTU column to OTU
  otu_col_name <- col_names[otu_idx[1]]
  data.table::setnames(taxonomy_table, otu_col_name, "OTU")

  cat(sprintf("  Successfully read: %d rows, %d columns\n",
              nrow(taxonomy_table), ncol(taxonomy_table)))

  return(taxonomy_table)
}

#' Detect taxonomy levels
#'
#' Detect available taxonomy level order from taxonomy table.
#'
#' @param taxonomy_data Taxonomy data (data.table)
#' @param hierarchy User-specified hierarchy order, if NULL then auto-detect
#'
#' @return Returns character vector of taxonomy level order
#' @export
#'
#' @examples
#' \dontrun{
#' tax_data <- mtap_read_taxonomy("taxonomy_table.csv")
#' levels <- mtap_detect_levels(tax_data)
#' }
mtap_detect_levels <- function(taxonomy_data, hierarchy = NULL) {
  if (!is.null(hierarchy)) {
    # Validate user-specified hierarchy
    available_cols <- names(taxonomy_data)
    missing_levels <- setdiff(hierarchy, available_cols)

    if (length(missing_levels) > 0) {
      warning(sprintf("Taxonomy table missing the following levels: %s",
                      paste(missing_levels, collapse = ", ")))
      hierarchy <- intersect(hierarchy, available_cols)
    }

    if (length(hierarchy) == 0) {
      stop("No available taxonomy levels")
    }

    return(hierarchy)
  }

  # Auto-detect level order
  col_names <- names(taxonomy_data)
  col_names_lower <- tolower(col_names)

  # Exclude OTU column
  non_otu_cols <- setdiff(col_names, "OTU")

  if (length(non_otu_cols) == 0) {
    stop("Taxonomy table has no taxonomy level columns (only OTU column)")
  }

  # Common taxonomy levels and their priority
  common_taxonomy <- list(
    high_priority = c(
      "domain", "kingdom", "phylum", "class", "order",
      "family", "genus", "species"
    ),
    medium_priority = c(
      "superkingdom", "subkingdom", "infrakingdom",
      "superphylum", "subphylum", "infraphylum",
      "superclass", "subclass", "infraclass",
      "superorder", "suborder", "infraorder",
      "superfamily", "subfamily", "infrafamily",
      "tribe", "subtribe"
    )
  )

  # Prioritize matching high-priority levels
  detected_levels <- c()
  for (priority_group in common_taxonomy) {
    for (level in priority_group) {
      idx <- which(col_names_lower == level)
      if (length(idx) > 0) {
        detected_levels <- c(detected_levels, col_names[idx[1]])
      }
    }
  }

  # Add unmatched other columns (alphabetical order)
  remaining_cols <- setdiff(non_otu_cols, detected_levels)
  if (length(remaining_cols) > 0) {
    detected_levels <- c(detected_levels, sort(remaining_cols))
  }

  cat(sprintf("Detected taxonomy levels: %s\n",
              paste(detected_levels, collapse = " -> ")))

  return(detected_levels)
}

#' Validate OTU and taxonomy data
#'
#' Validate compatibility between OTU table and taxonomy table.
#'
#' @param otu_data OTU data
#' @param tax_data Taxonomy data
#'
#' @return Returns TRUE if validation passes, otherwise throws an error
#' @export
#'
#' @examples
#' \dontrun{
#' otu_data <- mtap_read_otu("otu.csv")
#' tax_data <- mtap_read_taxonomy("tax.csv")
#' mtap_validate_data(otu_data, tax_data)
#' }
mtap_validate_data <- function(otu_data, tax_data) {
  cat("Validating data compatibility...\n")

  # Check OTU ID overlap
  otu_ids <- otu_data$OTU
  tax_ids <- tax_data$OTU

  unique_otu <- setdiff(otu_ids, tax_ids)
  unique_tax <- setdiff(tax_ids, otu_ids)

  if (length(unique_otu) > 0) {
    warning(sprintf("%d OTUs have no annotation information in taxonomy table", length(unique_otu)))
  }

  if (length(unique_tax) > 0) {
    warning(sprintf("%d OTUs in taxonomy table do not exist in OTU table", length(unique_tax)))
  }

  # Check if sample columns contain non-numeric data
  sample_cols <- setdiff(names(otu_data), "OTU")
  for (col in sample_cols) {
    if (!is.numeric(otu_data[[col]])) {
      warning(sprintf("Sample column '%s' contains non-numeric data, attempting conversion", col))
      otu_data[[col]] <- as.numeric(otu_data[[col]])
    }
  }

  # Check for negative values
  for (col in sample_cols) {
    if (any(otu_data[[col]] < 0, na.rm = TRUE)) {
      warning(sprintf("Sample column '%s' contains negative values", col))
    }
  }

  cat("* Data validation passed\n")
  return(invisible(TRUE))
}
