/* 00_setup.sas - SAS OnDemand setup for the psychosis brain volume analysis module. */

options nodate nonumber validvarname=v7;
ods graphics on;

%let project_id = psychosis_brain_volume_analysis;

%macro set_portfolio_root();
    %global portfolio_root;
    %let portfolio_root = /home/&sysuserid;

    %if not %sysfunc(fileexist(&portfolio_root/Projects/&project_id)) and
        %sysfunc(fileexist(&portfolio_root/biostat-portfolio-sas/Projects/&project_id)) %then %do;
        %let portfolio_root = &portfolio_root/biostat-portfolio-sas;
    %end;
%mend;

%set_portfolio_root();

%let analysis_root = &portfolio_root/Projects/&project_id;
%let data_dir = &analysis_root/00_data;
%let derived_dir = &analysis_root/00_data/00_derived;
%let program_dir = &analysis_root/01_programs;
%let result_dir = &analysis_root/02_results;
%let log_dir = &analysis_root/03_logs;

%let adsl_csv = &data_dir/adsl.csv;
%let admri_csv = &data_dir/admri.csv;
%let adtte_csv = &data_dir/adtte.csv;
%let adae_csv = &data_dir/adae.csv;
%let adrand_csv = &data_dir/adrand.csv;

options dlcreatedir;
libname _drv "&derived_dir";
libname _res "&result_dir";
libname _log "&log_dir";
libname _drv clear;
libname _res clear;
libname _log clear;
options nodlcreatedir;

libname psydat "&derived_dir";

proc format;
    value psychf
        0 = "Healthy control"
        1 = "Psychosis spectrum";
    value nonrightf
        0 = "Right-handed"
        1 = "Non-right-handed";
    value cnsrf
        0 = "Event"
        1 = "Censored";
run;

%put NOTE: analysis_root = &analysis_root;
%put NOTE: data_dir      = &data_dir;
%put NOTE: program_dir   = &program_dir;
%put NOTE: result_dir    = &result_dir;
%put NOTE: log_dir       = &log_dir;
