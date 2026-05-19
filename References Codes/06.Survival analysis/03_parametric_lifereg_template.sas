/********************************************************************************
Program: 03_parametric_lifereg_template.sas
Purpose: Parametric accelerated failure time models using PROC LIFEREG.
********************************************************************************/

%let data = work.surv;

/* Weibull AFT model */
proc lifereg data=&data.;
   class treatment(ref="Placebo") sex(ref="F") site;
   model time_months*status(0) = treatment age sex baseline site / dist=weibull;
   output out=work.weibull_pred quantiles=.25 .50 .75 pred=q25 q50 q75;
   title "Parametric survival model: Weibull AFT";
run;

/* Compare alternative distributions */
proc lifereg data=&data.;
   class treatment(ref="Placebo") sex(ref="F") site;
   model time_months*status(0) = treatment age sex baseline site / dist=lognormal;
   title "Parametric survival model: lognormal AFT";
run;

proc lifereg data=&data.;
   class treatment(ref="Placebo") sex(ref="F") site;
   model time_months*status(0) = treatment age sex baseline site / dist=exponential;
   title "Parametric survival model: exponential";
run;

/* Interval-censored template: lower and upper define censoring interval */
proc lifereg data=work.interval_surv;
   class treatment(ref="Placebo") sex(ref="F");
   model (lower_time, upper_time) = treatment age sex baseline / dist=weibull;
   title "Interval-censored parametric survival model";
run;

