/********************************************************************************
Program: 02_multiple_imputation_mianalyze.sas
Purpose: Multiple imputation and pooled inference.
********************************************************************************/

%let data = work.analysis;

/* Use numeric design variables when pooling with PROC MIANALYZE. */
data work.mi_base;
   set &data.;
   trt_active = (treatment = "Active");
   sex_m = (sex = "M");
run;

/* Impute mixed continuous/categorical variables */
proc mi data=work.mi_base out=work.mi_data seed=20260512 nimpute=20;
   class response;
   fcs logistic(response = trt_active sex_m age baseline biomarker)
       reg(outcome = trt_active sex_m age baseline biomarker);
   var trt_active sex_m age baseline biomarker outcome response;
   title "Multiple imputation with FCS";
run;

/* Analyze each imputed dataset: linear endpoint */
ods output ParameterEstimates=work.mi_reg_params;
proc reg data=work.mi_data;
   by _imputation_;
   model outcome = trt_active baseline age sex_m;
run;
quit;

proc mianalyze parms=work.mi_reg_params;
   modeleffects Intercept trt_active baseline age sex_m;
   title "Pooled linear model estimates";
run;

/* Analyze each imputed dataset: logistic endpoint */
ods output ParameterEstimates=work.mi_logit_params;
proc logistic data=work.mi_data descending;
   by _imputation_;
   model response = trt_active baseline age sex_m;
run;

proc mianalyze parms=work.mi_logit_params;
   modeleffects Intercept trt_active baseline age sex_m;
   title "Pooled logistic model estimates";
run;
