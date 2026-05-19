/********************************************************************************
Program: 01_proc_power_common_templates.sas
Purpose: Common PROC POWER templates for planning studies.
********************************************************************************/

/* Two-sample mean difference */
proc power;
   twosamplemeans
      test=diff
      meandiff = 5
      stddev = 10
      power = 0.80
      npergroup = .;
   title "Sample size for two-sample means";
run;

/* Paired mean difference */
proc power;
   pairedmeans
      meandiff = 3
      stddev = 8
      corr = 0.50
      power = 0.80
      npairs = .;
   title "Sample size for paired means";
run;

/* Two independent proportions */
proc power;
   twosamplefreq
      test = pchi
      groupproportions = (0.30 0.45)
      power = 0.80
      npergroup = .;
   title "Sample size for two proportions";
run;

/* Correlation test */
proc power;
   onecorr
      corr = 0.30
      nullcorr = 0
      power = 0.80
      ntotal = .;
   title "Sample size for correlation";
run;

/* Log-rank survival comparison. Check SAS version documentation for options. */
proc power;
   twosamplesurvival
      test = logrank
      groupsurvival = (0.65 0.78)
      accrualtime = 12
      followuptime = 24
      power = 0.80
      npergroup = .;
   title "Approximate sample size for log-rank test";
run;

