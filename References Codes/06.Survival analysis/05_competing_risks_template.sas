/********************************************************************************
Program: 05_competing_risks_template.sas
Purpose: Competing risks cumulative incidence and regression skeleton.
Convention: event_code = 0 censored, 1 event of interest, 2 competing event.
********************************************************************************/

%let data = work.competing_risk;

proc freq data=&data.;
   tables treatment*event_code / missing;
   title "Competing risk event counts";
run;

/* Cumulative incidence for event of interest */
proc lifetest data=&data. plots=cif;
   time time_months*event_code(0) / eventcode=1;
   strata treatment;
   title "Cumulative incidence function for event code 1";
run;

/* Cause-specific Cox model: censor competing events */
data work.cause_specific;
   set &data.;
   status_cs = (event_code = 1);
run;

proc phreg data=work.cause_specific;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model time_months*status_cs(0) = treatment age sex baseline / ties=efron;
   hazardratio treatment / diff=ref;
   title "Cause-specific Cox model for event code 1";
run;

/* Fine-Gray subdistribution hazard model in PROC PHREG */
proc phreg data=&data.;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model time_months*event_code(0) = treatment age sex baseline / eventcode=1;
   hazardratio treatment / diff=ref;
   title "Fine-Gray model for event code 1";
run;

