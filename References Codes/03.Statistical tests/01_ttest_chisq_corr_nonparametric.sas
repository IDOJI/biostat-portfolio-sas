/********************************************************************************
Program: 01_ttest_chisq_corr_nonparametric.sas
Purpose: Common hypothesis tests for biostatistics analyses.
********************************************************************************/

%let data = work.analysis;

/* Two-sample t test */
proc ttest data=&data.;
   class treatment;
   var change;
   title "Two-sample t test: change by treatment";
run;

/* Paired t test */
proc ttest data=&data.;
   paired baseline*outcome;
   title "Paired t test: baseline vs outcome";
run;

/* Chi-square and Fisher exact tests */
proc freq data=&data.;
   tables treatment*response / chisq fisher expected relrisk;
   title "Treatment by response";
run;

/* Correlation */
proc corr data=&data. pearson spearman plots=matrix(histogram);
   var age baseline outcome change;
   title "Correlation matrix";
run;

/* Wilcoxon rank-sum / Kruskal-Wallis */
proc npar1way data=&data. wilcoxon;
   class treatment;
   var change;
   title "Nonparametric comparison by treatment";
run;

/* One-way ANOVA */
proc glm data=&data.;
   class treatment;
   model change = treatment;
   means treatment / hovtest=levene tukey;
   title "ANOVA with group comparison";
quit;

