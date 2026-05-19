/********************************************************************************
Program: 01_sample_size_overview.sas
Purpose: Shallow PROC POWER tour for common sample size planning situations.

Key idea:
  endpoint type + study design + primary hypothesis + planned analysis
  determines the sample size inputs and formula.

Inputs are intentionally illustrative. Replace them before using this for a
protocol or grant.
********************************************************************************/

%macro include_project_setup();
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/sample-size computation/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/sample-size computation/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup();

ods html path="&result_dir"
    file="01_sample_size_overview.html"
    style=htmlblue;

title1 "Sample Size Computation Overview";
footnote1 "Illustrative assumptions only; replace with protocol-specific values.";

/********************************************************************************
1. Continuous endpoint, independent two-arm comparison

Example endpoint:
  Blood pressure, HbA1c, biomarker, cholesterol.

Primary analysis idea:
  Treatment group mean versus control group mean.

Main inputs:
  Expected mean difference, common SD, alpha, power.
********************************************************************************/

title2 "1. Independent Two-Sample Mean Difference";

proc power;
    twosamplemeans
        test = diff
        groupmeans = 0 | 5
        stddev = 10
        alpha = 0.05
        power = 0.80 0.90
        npergroup = .;
run;

/********************************************************************************
2. Paired endpoint, pre/post or matched-pair comparison

Example endpoint:
  Baseline versus week 12 blood pressure in the same person.

Primary analysis idea:
  Analyze the within-person difference, D = post - pre.

Important detail:
  PROC POWER PAIREDMEANS parameterizes variability using common member SD plus
  within-pair correlation. If a pilot study reports SD(D), translate it through:

    SD(D) = sqrt(2 * member_SD**2 * (1 - corr))

  The DATA step below starts from SD(D)=10 and corr=0.50, then computes a
  compatible member_SD for PROC POWER.
********************************************************************************/

%let paired_diff_sd = 10;
%let paired_corr = 0.50;

data paired_variability_inputs;
    paired_difference_sd = &paired_diff_sd;
    paired_correlation = &paired_corr;
    member_sd_for_proc_power =
        paired_difference_sd / sqrt(2 * (1 - paired_correlation));
    call symputx("paired_member_sd", member_sd_for_proc_power);
run;

title2 "2A. Paired Variability Translation";

proc print data=paired_variability_inputs noobs label;
    label paired_difference_sd = "Pilot SD of paired difference"
          paired_correlation = "Assumed pre/post correlation"
          member_sd_for_proc_power = "Common member SD used by PROC POWER";
run;

title2 "2B. Paired Mean Difference";

proc power;
    pairedmeans
        test = diff
        meandiff = 5
        corr = &paired_corr
        stddev = &paired_member_sd
        alpha = 0.05
        power = 0.80
        npairs = .;
run;

/********************************************************************************
3. Binary endpoint, two independent proportions

Example endpoint:
  Response, remission, adverse event occurrence.

Primary analysis idea:
  Compare treatment and control response proportions.

Main inputs:
  Control proportion, treatment proportion, alpha, power.
********************************************************************************/

title2 "3. Independent Two-Sample Proportion Difference";

proc power;
    twosamplefreq
        test = pchi
        groupproportions = (0.30 0.50)
        alpha = 0.05
        power = 0.80 0.90
        npergroup = .;
run;

/********************************************************************************
4. Survival endpoint, time-to-event comparison

Example endpoint:
  Overall survival, progression-free survival, time to relapse.

Primary analysis idea:
  Compare survival curves with a log-rank test. A Cox model can be the final
  analysis, but planning is often log-rank based.

Main inputs:
  Hazard ratio, reference hazard or survival curve, accrual time, follow-up time,
  alpha, power, and loss/dropout assumptions.
********************************************************************************/

title2 "4. Time-to-Event Endpoint: Log-Rank Planning";

proc power;
    twosamplesurvival
        test = logrank
        hazardratio = 0.70
        refsurvexphazard = 0.05
        accrualtime = 12
        followuptime = 12
        alpha = 0.05
        power = 0.80
        ntotal = .;
run;

/********************************************************************************
5. Baseline-adjusted continuous endpoint, simple ANCOVA intuition

Example endpoint:
  Week 12 outcome adjusted for baseline value.

Primary analysis idea:
  Y_followup = treatment + baseline + error.

Shallow planning shortcut:
  If baseline explains some follow-up variation, the residual SD can be smaller
  than the raw follow-up SD. The rough relationship below uses:

    residual_SD = raw_SD * sqrt(1 - baseline_followup_corr**2)

For protocol-level planning, use the exact planned model, GLMPOWER, or simulation.
********************************************************************************/

%let raw_followup_sd = 10;
%let baseline_followup_corr = 0.60;

data ancova_variability_inputs;
    raw_followup_sd = &raw_followup_sd;
    baseline_followup_corr = &baseline_followup_corr;
    approximate_residual_sd =
        raw_followup_sd * sqrt(1 - baseline_followup_corr**2);
    call symputx("ancova_residual_sd", approximate_residual_sd);
run;

title2 "5A. ANCOVA Residual SD Approximation";

proc print data=ancova_variability_inputs noobs label;
    label raw_followup_sd = "Raw follow-up SD"
          baseline_followup_corr = "Baseline-follow-up correlation"
          approximate_residual_sd = "Approximate residual SD";
run;

title2 "5B. Baseline-Adjusted Mean Difference Approximation";

proc power;
    twosamplemeans
        test = diff
        meandiff = 5
        stddev = &ancova_residual_sd
        alpha = 0.05
        power = 0.80
        npergroup = .;
run;

/********************************************************************************
6. Non-inferiority mean comparison

Example objective:
  Show that a new treatment is not worse than control by more than margin M.

Primary hypothesis idea for treatment-control mean difference:
  H0: treatment - control <= -M
  H1: treatment - control >  -M

In this example:
  M = 5, expected difference = 0, one-sided alpha = 0.025.
********************************************************************************/

title2 "6. Non-Inferiority Mean Difference";

proc power;
    twosamplemeans
        test = diff
        meandiff = 0
        nulldiff = -5
        sides = U
        stddev = 10
        alpha = 0.025
        power = 0.80
        npergroup = .;
run;

/********************************************************************************
7. Cluster randomized design, design-effect inflation

Example design:
  Hospitals, schools, or clinics are randomized instead of individuals.

Primary analysis idea:
  Start from an individual-level sample size, then inflate for within-cluster
  similarity.

Design effect:
  1 + (m - 1) * ICC
********************************************************************************/

title2 "7. Cluster Randomized Design Effect";

data cluster_design_effect;
    individual_n_per_group = 64;
    cluster_size = 20;
    icc = 0.02;
    dropout_rate = 0.10;

    design_effect = 1 + (cluster_size - 1) * icc;
    n_after_clustering = ceil(individual_n_per_group * design_effect);
    n_with_dropout = ceil(n_after_clustering / (1 - dropout_rate));
    clusters_per_group = ceil(n_with_dropout / cluster_size);

    label individual_n_per_group = "Individual-randomized n per group"
          cluster_size = "Average cluster size"
          icc = "Intraclass correlation coefficient"
          dropout_rate = "Expected dropout rate"
          design_effect = "Design effect"
          n_after_clustering = "Inflated n per group"
          n_with_dropout = "Inflated n per group with dropout"
          clusters_per_group = "Clusters per group";
run;

proc print data=cluster_design_effect noobs label;
run;

ods html close;
title;
footnote;
