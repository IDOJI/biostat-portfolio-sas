/********************************************************************************
Program: 04_discrete_time_logistic_survival.sas
Purpose: Discrete-time survival analysis using person-period data.
********************************************************************************/

/* Build person-period data from subject-level survival data */
data work.person_period;
   set work.surv;
   do interval = 1 to ceil(time_months);
      event_interval = (status = 1 and interval = ceil(time_months));
      output;
      if event_interval then leave;
   end;
run;

/* Pooled logistic model */
proc logistic data=work.person_period descending;
   class treatment(ref="Placebo") sex(ref="F") interval / param=ref;
   model event_interval = treatment interval age sex baseline;
   oddsratio treatment;
   title "Discrete-time survival model: pooled logistic";
run;

/* Complementary log-log link approximates proportional hazards in discrete time */
proc logistic data=work.person_period descending;
   class treatment(ref="Placebo") sex(ref="F") interval / param=ref;
   model event_interval = treatment interval age sex baseline / link=cloglog;
   title "Discrete-time survival model: complementary log-log";
run;

