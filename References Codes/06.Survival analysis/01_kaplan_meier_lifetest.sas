/********************************************************************************
Program: 01_kaplan_meier_lifetest.sas
Purpose: Kaplan-Meier curves, median survival, and log-rank tests.
********************************************************************************/

%let data = work.surv;

ods graphics on;

proc lifetest data=&data. plots=survival(atrisk cb=hw test);
   time time_months*status(0);
   strata treatment / test=logrank adjust=sidak;
   title "Kaplan-Meier survival by treatment";
run;

/* Save survival estimates */
ods output ProductLimitEstimates=work.km_estimates
           Quartiles=work.km_quartiles
           HomTests=work.km_tests;

proc lifetest data=&data. notable;
   time time_months*status(0);
   strata treatment;
run;

ods output close;

proc print data=work.km_quartiles;
   title "Median survival estimates";
run;

