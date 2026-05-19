/********************************************************************************
Program: 00_project_setup.sas
Purpose: Reusable project setup for SAS biostatistics analyses.
Replace: ROOT, project name, input/output paths.
********************************************************************************/

/* 1. Session behavior */
options nodate nonumber validvarname=v7 mprint mlogic symbolgen;
ods graphics on;

/* 2. Project paths for SAS OnDemand */
%let project_id = my_project;
%let portfolio_root = /home/&sysuserid;
%let root = &portfolio_root/Projects/&project_id;
%let raw  = &root./00_data;
%let adam = &root./00_data/00_derived;
%let out  = &root./02_results;
%let log  = &root./03_logs;

options dlcreatedir;
libname _adam "&adam.";
libname _out  "&out.";
libname _log  "&log.";
libname _adam clear;
libname _out clear;
libname _log clear;
options nodlcreatedir;

libname raw  "&raw.";
libname adam "&adam.";

/* 3. Useful ODS destinations */
ods listing;
ods html path="&out." file="analysis_index.html" style=htmlblue;

/* 4. Basic safety checks */
%macro assert_dataset_exists(data=);
   %if not %sysfunc(exist(&data.)) %then %do;
      %put ERROR: Required dataset &data. does not exist.;
      %abort cancel;
   %end;
%mend;

%macro assert_variable_exists(data=, var=);
   %local dsid vnum rc;
   %let dsid = %sysfunc(open(&data.));
   %if &dsid. = 0 %then %do;
      %put ERROR: Cannot open dataset &data..;
      %abort cancel;
   %end;
   %let vnum = %sysfunc(varnum(&dsid., &var.));
   %let rc = %sysfunc(close(&dsid.));
   %if &vnum. = 0 %then %do;
      %put ERROR: Variable &var. not found in &data..;
      %abort cancel;
   %end;
%mend;

/* Example:
%assert_dataset_exists(data=adam.adsl);
%assert_variable_exists(data=adam.adsl, var=treatment);
*/

title;
footnote;
