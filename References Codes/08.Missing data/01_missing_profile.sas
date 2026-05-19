/********************************************************************************
Program: 01_missing_profile.sas
Purpose: Profile missingness before modeling or imputation.
********************************************************************************/

%let data = work.analysis;

proc means data=&data. n nmiss;
   var age baseline outcome change biomarker;
   title "Missing counts for continuous variables";
run;

proc freq data=&data.;
   tables treatment sex age_group response / missing;
   title "Missing levels for categorical variables";
run;

/* Missing data patterns */
proc mi data=&data. nimpute=0;
   class treatment sex response;
   var treatment sex age baseline outcome response biomarker;
   title "Missing data pattern";
run;

/* Create missingness indicators for exploration */
data work.missing_flags;
   set &data.;
   miss_outcome = missing(outcome);
   miss_biomarker = missing(biomarker);
run;

proc logistic data=work.missing_flags descending;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model miss_outcome = treatment age sex baseline;
   title "Explore predictors of missing outcome";
run;

