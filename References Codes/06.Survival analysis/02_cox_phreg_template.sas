/********************************************************************************
Program: 02_cox_phreg_template.sas
Purpose: Cox proportional hazards regression with diagnostics.
********************************************************************************/

%let data = work.surv;

proc phreg data=&data. plots(overlay)=survival;
   class treatment(ref="Placebo") sex(ref="F") site / param=ref;
   model time_months*status(0) = treatment age sex baseline site / ties=efron;
   hazardratio treatment / diff=ref cl=wald;
   hazardratio age / units=10 cl=wald;
   assess ph / resample seed=20260512;
   baseline out=work.cox_baseline survival=surv lower=surv_lcl upper=surv_ucl;
   title "Adjusted Cox proportional hazards model";
run;

/* Time-dependent covariate example for PH violation exploration */
data work.surv_td;
   set &data.;
   log_time = log(max(time_months, 0.01));
   trt_log_time = (treatment = "Active") * log_time;
run;

proc phreg data=work.surv_td;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model time_months*status(0) = treatment trt_log_time age sex baseline / ties=efron;
   title "Cox model with treatment-by-log-time interaction";
run;

