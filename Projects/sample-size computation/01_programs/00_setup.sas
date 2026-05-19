/* 00_setup.sas - SAS OnDemand setup for the sample size computation module. */

options nodate nonumber validvarname=v7;
ods graphics on;

%let project_id = sample-size computation;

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
%let program_dir = &analysis_root/01_programs;
%let result_dir = &analysis_root/02_results;
%let log_dir = &analysis_root/03_logs;
%let interpretation_dir = &analysis_root/04_interpretation;

options dlcreatedir;
libname _res "&result_dir";
libname _log "&log_dir";
libname _res clear;
libname _log clear;
options nodlcreatedir;

%put NOTE: analysis_root      = &analysis_root;
%put NOTE: program_dir        = &program_dir;
%put NOTE: result_dir         = &result_dir;
%put NOTE: log_dir            = &log_dir;
%put NOTE: interpretation_dir = &interpretation_dir;
