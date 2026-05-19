/********************************************************************************
Program: 00_survival_data_template.sas
Purpose: Build analysis-ready time-to-event variables.
********************************************************************************/

data work.surv;
   set work.analysis_raw;

   /* Replace these with your actual date variables */
   start_date = index_date;
   end_date   = min(event_date, censor_date);

   time_days = end_date - start_date + 1;
   time_months = time_days / 30.4375;
   time_years  = time_days / 365.25;

   status = (not missing(event_date) and event_date <= censor_date);

   length event_label $20;
   if status = 1 then event_label = "Event";
   else event_label = "Censored";

   if time_days <= 0 then delete;

   format start_date end_date event_date censor_date yymmdd10.;
run;

proc freq data=work.surv;
   tables treatment*status / missing;
   title "Event counts by treatment";
run;

proc means data=work.surv n mean median min max;
   class treatment status;
   var time_months;
   title "Follow-up time by treatment and event status";
run;

