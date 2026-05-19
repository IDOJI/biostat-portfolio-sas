# Synthetic data generator for:
# SAS-Based Analysis of Brain Volume in Psychosis Spectrum Patients

set.seed(20260512)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
if (length(file_arg) > 0) {
  data_dir <- dirname(normalizePath(sub("^--file=", "", file_arg[1])))
} else {
  data_dir <- getwd()
}

clip <- function(x, lower, upper) pmin(pmax(x, lower), upper)
pick <- function(x, n, prob = NULL) sample(x, n, replace = TRUE, prob = prob)
round1 <- function(x) round(x, 1)
round2 <- function(x) round(x, 2)

n_per_group <- 90
groups <- rep(c("Healthy control", "First-episode psychosis", "Chronic psychosis"),
              each = n_per_group)
n <- length(groups)
usubjid <- sprintf("PSY-%03d", seq_len(n))
groupn <- match(groups, c("Healthy control", "First-episode psychosis", "Chronic psychosis"))
psychosis <- as.integer(groups != "Healthy control")

sex_prob_male <- ifelse(groups == "Healthy control", 0.48,
                        ifelse(groups == "First-episode psychosis", 0.58, 0.62))
sex <- ifelse(runif(n) < sex_prob_male, "Male", "Female")

hand <- vapply(groups, function(g) {
  if (g == "Healthy control") {
    pick(c("Right", "Left", "Mixed"), 1, c(0.86, 0.09, 0.05))
  } else {
    pick(c("Right", "Left", "Mixed"), 1, c(0.78, 0.14, 0.08))
  }
}, character(1))
nonright <- as.integer(hand %in% c("Left", "Mixed"))

site <- pick(c("Site A", "Site B", "Site C"), n, c(0.34, 0.33, 0.33))

age_mean <- ifelse(groups == "Healthy control", 31,
                   ifelse(groups == "First-episode psychosis", 28, 37))
age <- round1(clip(rnorm(n, age_mean, 7.5), 18, 58))

tiv <- round1(clip(rnorm(
  n,
  mean = 1500 + ifelse(sex == "Male", 105, -25) +
    ifelse(site == "Site B", 18, ifelse(site == "Site C", -12, 0)),
  sd = 90
), 1250, 1800))

illdur <- meddur <- cpzeq <- rep(NA_real_, n)
fep <- groups == "First-episode psychosis"
chronic <- groups == "Chronic psychosis"

illdur[fep] <- round2(runif(sum(fep), 0.1, 2.0))
illdur[chronic] <- round2(clip(2.5 + rgamma(sum(chronic), shape = 3.0, scale = 2.0), 3, 18))

meddur[fep] <- round2(clip(illdur[fep] * runif(sum(fep), 0.35, 0.95), 0.05, 2.0))
meddur[chronic] <- round2(clip(illdur[chronic] - runif(sum(chronic), 0.1, 2.5), 0.5, 17.5))

cpzeq[fep] <- round(clip(rnorm(sum(fep), 280, 90), 75, 600), 0)
cpzeq[chronic] <- round(clip(rnorm(sum(chronic), 440, 130), 100, 850), 0)

dose_cut <- median(cpzeq[psychosis == 1], na.rm = TRUE)
dosegrp <- rep(NA_character_, n)
dosegrp[psychosis == 1] <- ifelse(cpzeq[psychosis == 1] >= dose_cut,
                                  "High dose", "Low dose")
cum_cpz <- round1(cpzeq * meddur)

adsl <- data.frame(
  USUBJID = usubjid,
  GROUP = groups,
  GROUPN = groupn,
  PSYCHOSIS = psychosis,
  AGE = age,
  SEX = sex,
  HAND = hand,
  NONRIGHT = nonright,
  SITE = site,
  TIV = tiv,
  ILLDUR = illdur,
  MEDDUR = meddur,
  CPZEQ = cpzeq,
  CUM_CPZ = cum_cpz,
  DOSEGRP = dosegrp,
  stringsAsFactors = FALSE
)

group_effect_hippo <- ifelse(groups == "Healthy control", 0,
                             ifelse(groups == "First-episode psychosis", -230, -430))
med_effect_hippo <- ifelse(psychosis == 1, -0.10 * cpzeq - 7 * meddur - 8 * illdur, 0)
hippo_base <- 7600 + group_effect_hippo - 8 * (age - 30) +
  1.6 * (tiv - 1500) + ifelse(sex == "Male", 80, 0) +
  med_effect_hippo + rnorm(n, 0, 210)
hippo_base <- clip(hippo_base, 5500, 8500)

asym_base <- rnorm(n, ifelse(nonright == 1, -0.010, 0.006) +
                     ifelse(groups == "Chronic psychosis", -0.003, 0), 0.018)

pallidum_base <- 3300 + ifelse(groups == "Healthy control", 0,
                               ifelse(groups == "First-episode psychosis", 120, 220)) +
  0.35 * (tiv - 1500) + rnorm(n, 0, 180)

ventricle_base <- 15000 + ifelse(groups == "Healthy control", 0,
                                 ifelse(groups == "First-episode psychosis", 1200, 2500)) +
  55 * (age - 30) + ifelse(sex == "Male", 450, 0) + rnorm(n, 0, 1600)

tbv_base <- 1160 + 0.55 * (tiv - 1500) - 1.2 * (age - 30) +
  ifelse(groups == "Healthy control", 0,
         ifelse(groups == "First-episode psychosis", -15, -30)) -
  ifelse(psychosis == 1, 0.018 * cpzeq, 0) + rnorm(n, 0, 35)

visit_def <- data.frame(
  VISIT = c("Baseline", "Month 6", "Month 12"),
  VISITN = c(0, 6, 12),
  stringsAsFactors = FALSE
)

mri_rows <- vector("list", n * nrow(visit_def))
row_i <- 0
for (i in seq_len(n)) {
  annual_change <- if (groups[i] == "Healthy control") {
    rnorm(1, -8, 35)
  } else if (groups[i] == "First-episode psychosis") {
    rnorm(1, -55 - 0.018 * cpzeq[i], 45)
  } else {
    rnorm(1, -70 - 0.020 * cpzeq[i], 50)
  }

  for (v in seq_len(nrow(visit_def))) {
    visitn <- visit_def$VISITN[v]
    missing_scan <- FALSE
    miss_reason <- ""

    if (visitn > 0) {
      p_missing <- ifelse(visitn == 6, 0.04, 0.10) +
        ifelse(psychosis[i] == 1, 0.05, 0) +
        ifelse(!is.na(dosegrp[i]) && dosegrp[i] == "High dose", 0.03, 0)
      missing_scan <- runif(1) < p_missing
      if (missing_scan) {
        miss_reason <- pick(c("Dropout", "Relapse", "Scan failure", "Withdrawal"),
                            1, c(0.35, 0.30, 0.20, 0.15))
      }
    }

    if (missing_scan) {
      hippo_tot <- hippo_l <- hippo_r <- pallidum <- ventricle <- tbv <- NA_real_
      asym <- chg_hippo <- NA_real_
    } else {
      hippo_tot <- if (visitn == 0) {
        hippo_base[i]
      } else {
        hippo_base[i] + annual_change * (visitn / 12) + rnorm(1, 0, 70)
      }
      asym <- asym_base[i] + rnorm(1, 0, 0.006)
      hippo_l <- hippo_tot * (1 + asym) / 2
      hippo_r <- hippo_tot * (1 - asym) / 2
      pallidum <- pallidum_base[i] + ifelse(psychosis[i] == 1, 35 * (visitn / 12), 0) +
        rnorm(1, 0, 65)
      ventricle <- ventricle_base[i] + ifelse(psychosis[i] == 1, 360 * (visitn / 12), 85 * (visitn / 12)) +
        rnorm(1, 0, 450)
      tbv <- tbv_base[i] + ifelse(psychosis[i] == 1, -6.5 * (visitn / 12), -1.5 * (visitn / 12)) +
        rnorm(1, 0, 12)
      chg_hippo <- if (visitn == 0) 0 else hippo_tot - hippo_base[i]
    }

    row_i <- row_i + 1
    mri_rows[[row_i]] <- data.frame(
      USUBJID = usubjid[i],
      VISIT = visit_def$VISIT[v],
      VISITN = visitn,
      HIPPO_L = round1(hippo_l),
      HIPPO_R = round1(hippo_r),
      HIPPO_TOT = round1(hippo_tot),
      PALLIDUM = round1(pallidum),
      VENTRICLE = round1(ventricle),
      TBV = round1(tbv),
      ASYM_HIPPO = round(asym, 5),
      CHG_HIPPO = round1(chg_hippo),
      MISS_REASON = miss_reason,
      stringsAsFactors = FALSE
    )
  }
}
admri <- do.call(rbind, mri_rows)

base_mri <- admri[admri$VISITN == 0, c("USUBJID", "HIPPO_TOT")]
names(base_mri)[2] <- "BASE_HIPPO_TOT"
patients <- merge(adsl[adsl$PSYCHOSIS == 1, ], base_mri, by = "USUBJID")
patient_median_hippo <- median(patients$BASE_HIPPO_TOT, na.rm = TRUE)

linpred <- -3.4 +
  0.45 * (patients$GROUP == "Chronic psychosis") +
  0.35 * (patients$DOSEGRP == "High dose") +
  0.48 * (patients$BASE_HIPPO_TOT < patient_median_hippo) +
  0.035 * patients$ILLDUR
rate <- exp(linpred)
event_time <- rexp(nrow(patients), rate = rate)
event <- as.integer(event_time <= 12)
time <- round2(ifelse(event == 1, event_time, 12))
cnsr <- ifelse(event == 1, 0, 1)

adtte <- data.frame(
  USUBJID = patients$USUBJID,
  TIME = time,
  CNSR = cnsr,
  EVENT = event,
  EVENTDESC = ifelse(event == 1, "Relapse or hospitalization", "Censored"),
  GROUP = patients$GROUP,
  AGE = patients$AGE,
  SEX = patients$SEX,
  HAND = patients$HAND,
  NONRIGHT = patients$NONRIGHT,
  ILLDUR = patients$ILLDUR,
  MEDDUR = patients$MEDDUR,
  CPZEQ = patients$CPZEQ,
  DOSEGRP = patients$DOSEGRP,
  HIPPO_TOT = patients$BASE_HIPPO_TOT,
  stringsAsFactors = FALSE
)

ae_terms <- c("Weight gain", "Sedation", "Tremor", "Akathisia", "Hyperprolactinemia")
ae_rows <- list()
ae_i <- 0
for (i in seq_len(nrow(patients))) {
  p_any <- 0.38 +
    ifelse(patients$DOSEGRP[i] == "High dose", 0.16, 0) +
    ifelse(patients$GROUP[i] == "Chronic psychosis", 0.08, 0) +
    min(0.08, patients$CPZEQ[i] / 10000)
  if (runif(1) < p_any) {
    n_ae <- sample(1:3, 1, prob = c(0.62, 0.28, 0.10))
    sampled_ae <- sample(ae_terms, n_ae, replace = FALSE,
                         prob = c(0.25, 0.24, 0.18, 0.18, 0.15))
    for (j in seq_len(n_ae)) {
      ae_i <- ae_i + 1
      severity <- sample(c("Mild", "Moderate", "Severe"), 1, prob = c(0.48, 0.42, 0.10))
      ae_rows[[ae_i]] <- data.frame(
        USUBJID = patients$USUBJID[i],
        AESEQ = j,
        AEDECOD = sampled_ae[j],
        AESER = ifelse(runif(1) < 0.05 || severity == "Severe" && runif(1) < 0.10, "Y", "N"),
        AESEV = severity,
        AEREL = ifelse(runif(1) < 0.74, "Related", "Not related"),
        ASTDY = sample(1:330, 1),
        AENDY = NA_integer_,
        GROUP = patients$GROUP[i],
        DOSEGRP = patients$DOSEGRP[i],
        stringsAsFactors = FALSE
      )
      ae_rows[[ae_i]]$AENDY <- ae_rows[[ae_i]]$ASTDY + sample(2:45, 1)
    }
  }
}
adae <- do.call(rbind, ae_rows)

make_arm_sequence <- function(n_subjects) {
  block <- c("Standard medication management", "Dose optimization intervention",
             "Standard medication management", "Dose optimization intervention")
  out <- character(0)
  while (length(out) < n_subjects) {
    out <- c(out, sample(block, length(block), replace = FALSE))
  }
  out[seq_len(n_subjects)]
}

adrand_parts <- lapply(split(patients, paste(patients$SEX,
                                             ifelse(patients$NONRIGHT == 1, "Nonright", "Right"),
                                             sep = "_")), function(df) {
  df <- df[order(df$USUBJID), ]
  data.frame(
    USUBJID = df$USUBJID,
    STRATUM = paste(df$SEX, ifelse(df$NONRIGHT == 1, "Nonright", "Right"), sep = "_"),
    RANDSEQ = seq_len(nrow(df)),
    ARM = make_arm_sequence(nrow(df)),
    RANDDT = "2026-05-12",
    stringsAsFactors = FALSE
  )
})
adrand <- do.call(rbind, adrand_parts)
adrand <- adrand[order(adrand$USUBJID), ]

write.csv(adsl, file.path(data_dir, "adsl.csv"), row.names = FALSE, na = "")
write.csv(admri, file.path(data_dir, "admri.csv"), row.names = FALSE, na = "")
write.csv(adtte, file.path(data_dir, "adtte.csv"), row.names = FALSE, na = "")
write.csv(adae, file.path(data_dir, "adae.csv"), row.names = FALSE, na = "")
write.csv(adrand, file.path(data_dir, "adrand.csv"), row.names = FALSE, na = "")

summary_df <- data.frame(
  DATASET = c("ADSL", "ADMRI", "ADTTE", "ADAE", "ADRAND"),
  ROWS = c(nrow(adsl), nrow(admri), nrow(adtte), nrow(adae), nrow(adrand)),
  DESCRIPTION = c(
    "Subject-level cohort data",
    "Longitudinal MRI analysis data",
    "Patient-only relapse or hospitalization time-to-event data",
    "Patient-only adverse event data",
    "Optional appendix randomization-style pilot data"
  ),
  stringsAsFactors = FALSE
)
write.csv(summary_df, file.path(data_dir, "generation_summary.csv"),
          row.names = FALSE, na = "")

manifest <- c(
  "# Synthetic Psychosis MRI Data Manifest",
  "",
  paste0("Generated: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "",
  "## Design",
  "",
  "- 270 synthetic subjects: 90 healthy controls, 90 first-episode psychosis, 90 chronic psychosis.",
  "- MRI visits: Baseline, Month 6, Month 12.",
  "- Medication exposure variables are populated only for psychosis patients.",
  "- Healthy controls have missing medication variables rather than zero dose.",
  "- ADTTE and ADAE are patient-only datasets.",
  "",
  "## Primary Endpoint",
  "",
  "- HIPPO_TOT: total hippocampal volume, generated with lower mean values in psychosis groups.",
  "",
  "## Synthetic Assumptions",
  "",
  "- Chronic psychosis has longer illness duration and higher CPZ-equivalent dose on average.",
  "- Higher medication exposure and longer illness duration are mildly associated with lower hippocampal volume among patients.",
  "- Relapse risk is associated with chronic group, high dose, lower baseline hippocampal volume, and longer illness duration.",
  "- Adverse events are more frequent in the high-dose group.",
  "",
  "These data are simulated for portfolio programming practice and are not suitable for scientific inference."
)
writeLines(manifest, file.path(data_dir, "data_manifest.md"))

message("Synthetic psychosis MRI data written to: ", data_dir)
print(summary_df)
