/********************************************************************************
Program: 02_baseline_table_template.sas
Purpose: Baseline table skeleton for clinical/biostat projects.
********************************************************************************/

%let data = work.analysis;
%let group = treatment;
%let id = subject_id;

/* Continuous rows */
ods output summary=work.cont_summary;
proc means data=&data. n mean std median q1 q3 min max maxdec=2;
   class &group.;
   var age baseline;
run;

/* Categorical rows */
ods output crosstabfreqs=work.cat_summary;
proc freq data=&data.;
   tables &group.*(sex age_group) / missing;
run;

/* Group sample size */
proc freq data=&data. noprint;
   tables &group. / out=work.group_n(rename=(count=n_group));
run;

/* Simple printable table examples */
proc print data=work.cont_summary label;
   title "Continuous baseline summaries";
run;

proc print data=work.cat_summary label;
   where _type_ = "11";
   title "Categorical baseline summaries";
run;

/* Publication output shell */
ods excel file="&out./baseline_table.xlsx" options(sheet_name="Baseline");
proc report data=work.cont_summary nowd;
   columns &group. _stat_ age baseline;
   define &group. / group;
   define _stat_ / display "Statistic";
run;
ods excel close;

