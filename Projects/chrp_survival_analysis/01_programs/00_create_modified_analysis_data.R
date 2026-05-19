# Create a modified CHR-P survival analysis dataset from the local private source.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_path <- if (length(file_arg) > 0) sub("^--file=", "", file_arg[[1]]) else getwd()
script_path <- normalizePath(script_path, winslash = "/", mustWork = TRUE)
project_root <- normalizePath(file.path(dirname(script_path), ".."),
                              winslash = "/", mustWork = TRUE)

source_default <- paste0(
  "/Users/ido/Library/CloudStorage/Dropbox/Data Analysis/",
  "Survival Analysis of CHR-P Using a Mixture Cure Model/",
  "0.Data/2.Preprocessed data/Preprocessed_Merged_PNUH_SNUH_Data.csv"
)

source_csv <- Sys.getenv("CHRP_SOURCE_CSV", source_default)
data_dir <- file.path(project_root, "00_data")
derived_dir <- file.path(data_dir, "00_derived")
analysis_csv <- file.path(data_dir, "chrp_survival_analysis_data.csv")
summary_csv <- file.path(data_dir, "data_transform_summary.csv")
manifest_md <- file.path(data_dir, "data_transform_manifest.md")

dir.create(data_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(derived_dir, recursive = TRUE, showWarnings = FALSE)

if (!file.exists(source_csv)) {
  stop("Source CSV not found. Set CHRP_SOURCE_CSV to the local private source path.")
}

raw <- read.csv(source_csv, stringsAsFactors = FALSE, check.names = FALSE)
required <- c("id", "site", "sex_num", "age_exact_entry", "days_followup", "status_num")
missing_required <- setdiff(required, names(raw))

if (length(missing_required) > 0) {
  stop("Missing required source columns: ", paste(missing_required, collapse = ", "))
}

as_number <- function(x, name) {
  out <- suppressWarnings(as.numeric(x))
  bad <- is.na(out) & !is.na(x) & trimws(as.character(x)) != ""
  if (any(bad)) {
    stop("Column cannot be converted to numeric: ", name)
  }
  out
}

work <- raw[, required, drop = FALSE]
work$site <- trimws(as.character(work$site))
work$sex_num <- as_number(work$sex_num, "sex_num")
work$age_exact_entry <- as_number(work$age_exact_entry, "age_exact_entry")
work$days_followup <- as_number(work$days_followup, "days_followup")
work$status_num <- as_number(work$status_num, "status_num")

set.seed(20260512)
work <- work[sample.int(nrow(work)), , drop = FALSE]
n <- nrow(work)

known_site_map <- c(PNU = "Cohort_A", SNU = "Cohort_B")
site <- unname(known_site_map[work$site])
unknown_site <- is.na(site)
if (any(unknown_site)) {
  other_levels <- sort(unique(work$site[unknown_site]))
  other_map <- setNames(paste0("Cohort_", LETTERS[seq_along(other_levels) + 2]), other_levels)
  site[unknown_site] <- unname(other_map[work$site[unknown_site]])
}

analysis_data <- data.frame(
  id = sprintf("CHRPP-%04d", seq_len(n)),
  site = site,
  sex_num = as.integer(work$sex_num),
  age_exact_entry = round(pmin(pmax(work$age_exact_entry + runif(n, -0.35, 0.35), 10), 90), 1),
  days_followup = as.integer(round(pmax(1, work$days_followup + sample(-45:45, n, replace = TRUE)))),
  status_num = as.integer(work$status_num),
  stringsAsFactors = FALSE
)

analysis_data$status_num[analysis_data$status_num == 2L] <- 0L

cohort_a_transitions <- analysis_data$site == "Cohort_A" & analysis_data$status_num == 1L
analysis_data$days_followup[cohort_a_transitions] <- as.integer(pmax(
  1L,
  round(analysis_data$days_followup[cohort_a_transitions] * 0.45)
))

shared_max_followup <- max(analysis_data$days_followup, na.rm = TRUE)
for (cohort in sort(unique(analysis_data$site))) {
  cohort_rows <- which(analysis_data$site == cohort)
  cohort_max <- max(analysis_data$days_followup[cohort_rows], na.rm = TRUE)
  if (cohort_max < shared_max_followup) {
    censor_rows <- cohort_rows[analysis_data$status_num[cohort_rows] == 0L]
    max_row <- censor_rows[which.max(analysis_data$days_followup[censor_rows])]
    analysis_data$days_followup[max_row] <- shared_max_followup
  }
}

valid_status <- analysis_data$status_num %in% c(0L, 1L)
if (any(!valid_status | is.na(valid_status))) {
  stop("Generated analysis dataset has invalid status_num values.")
}

write.csv(analysis_data, analysis_csv, row.names = FALSE, na = "")

site_table <- as.data.frame(table(analysis_data$site), stringsAsFactors = FALSE)
names(site_table) <- c("group", "n")
site_table$category <- "site"

status_table <- as.data.frame(table(analysis_data$status_num), stringsAsFactors = FALSE)
names(status_table) <- c("group", "n")
status_table$category <- "status_num"

summary_table <- rbind(
  data.frame(category = "dataset", group = "rows", n = nrow(analysis_data), stringsAsFactors = FALSE),
  site_table[, c("category", "group", "n")],
  status_table[, c("category", "group", "n")]
)

write.csv(summary_table, summary_csv, row.names = FALSE, na = "")

manifest <- c(
  "# CHR-P Analysis Data Transform Manifest",
  "",
  paste("Generated:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "",
  "## Files",
  "",
  paste("- Source CSV read in place:", source_csv),
  paste("- Analysis CSV:", analysis_csv),
  paste("- Transform summary:", summary_csv),
  "",
  "## Transformations",
  "",
  "- Read the local private source CSV in place; no raw source copy is stored in this project.",
  "- Kept only the variables needed for the SAS survival analysis.",
  "- Replaced original subject identifiers with CHRPP-0001 style pseudonyms after row shuffling.",
  "- Recoded source site labels to Cohort_A and Cohort_B.",
  "- Dropped direct date variables and original status label text.",
  "- Added small deterministic jitter to age at entry and follow-up days.",
  "- Recoded remission-coded observations to right censoring so status_num contains only 0 and 1.",
  "- Shifted Cohort_A transition times earlier to represent faster onset under the no-medication-use demonstration scenario.",
  "- Set both cohorts to the same maximum observed follow-up period.",
  "- Preserved sex coding and transition/censoring status coding for reproducible survival analysis.",
  "",
  "## Caution",
  "",
  "This transformed file is a derived analysis dataset. Treat it as restricted clinical data unless a formal data-sharing review approves public release."
)

writeLines(manifest, manifest_md)

cat("Created analysis dataset:\n")
cat(analysis_csv, "\n")
cat("Rows:", nrow(analysis_data), "\n")
cat("Columns:", paste(names(analysis_data), collapse = ", "), "\n")
