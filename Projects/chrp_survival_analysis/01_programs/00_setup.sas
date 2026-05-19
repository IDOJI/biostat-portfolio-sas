/* 00_setup.sas - SAS OnDemand setup for the CHR-P survival analysis module. */

options nodate nonumber validvarname=v7;
ods graphics on;

%let project_id = chrp_survival_analysis;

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
%let derived_dir = &data_dir/00_derived;
%let program_dir = &analysis_root/01_programs;
%let result_dir = &analysis_root/02_results;
%let log_dir = &analysis_root/03_logs;

%let source_data_csv = &data_dir/chrp_survival_analysis_data.csv;

options dlcreatedir;
libname _drv "&derived_dir";
libname _res "&result_dir";
libname _log "&log_dir";
libname _drv clear;
libname _res clear;
libname _log clear;
options nodlcreatedir;

libname chrpdat "&derived_dir";

%put NOTE: analysis_root = &analysis_root;
%put NOTE: data_dir      = &data_dir;
%put NOTE: program_dir   = &program_dir;
%put NOTE: result_dir    = &result_dir;
%put NOTE: log_dir       = &log_dir;
