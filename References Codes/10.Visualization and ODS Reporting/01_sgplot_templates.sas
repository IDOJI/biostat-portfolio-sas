/********************************************************************************
Program: 01_sgplot_templates.sas
Purpose: Common statistical graphics for analysis review and reporting.
********************************************************************************/

%let data = work.analysis;

proc sgplot data=&data.;
   histogram change;
   density change / type=normal;
   title "Distribution of change from baseline";
run;

proc sgplot data=&data.;
   vbox change / category=treatment;
   yaxis label="Change from baseline";
   title "Change by treatment";
run;

proc sgplot data=&data.;
   scatter x=baseline y=outcome / group=treatment;
   reg x=baseline y=outcome / group=treatment;
   title "Outcome vs baseline";
run;

proc sgplot data=work.longitudinal;
   series x=visit y=mean_outcome / group=treatment markers;
   band x=visit lower=lcl upper=ucl / group=treatment transparency=.70;
   title "Mean outcome over time";
run;

