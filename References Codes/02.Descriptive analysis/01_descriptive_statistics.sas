/********************************************************************************
Program: 01_descriptive_statistics.sas
Purpose: Descriptive analysis for continuous and categorical variables.
********************************************************************************/

%let data = work.analysis;
%let class_vars = treatment sex age_group;
%let cont_vars = age baseline outcome change;

proc contents data=&data. varnum;
   title "Dataset structure";
run;

proc means data=&data. n nmiss mean std median q1 q3 min max maxdec=2;
   class treatment;
   var &cont_vars.;
   title "Continuous summaries by treatment";
run;

proc univariate data=&data. normal;
   class treatment;
   var baseline outcome change;
   histogram baseline outcome change / normal;
   qqplot baseline outcome change / normal(mu=est sigma=est);
   title "Distribution checks";
run;

proc freq data=&data.;
   tables &class_vars. / missing;
   title "Categorical distributions";
run;

proc freq data=&data.;
   tables treatment*(sex age_group) / chisq missing;
   title "Categorical summaries by treatment";
run;

