/* Shared setup for SAS OnDemand portfolio examples. */

options nodate nonumber validvarname=v7;
ods graphics on;

%macro set_portfolio_root();
    %global portfolio_root reference_root reference_results;

    /* SAS OnDemand default: upload Projects, References Codes, and data under Files (Home). */
    %let portfolio_root = /home/&sysuserid;

    /* Fallback: upload the full GitHub repository folder under Files (Home). */
    %if not %sysfunc(fileexist(&portfolio_root/References Codes/00.Project setup)) and
        %sysfunc(fileexist(&portfolio_root/biostat-portfolio-sas/References Codes/00.Project setup)) %then %do;
        %let portfolio_root = &portfolio_root/biostat-portfolio-sas;
    %end;

    %let reference_root = &portfolio_root/References Codes;
    %let reference_results = &reference_root/_example_results;
%mend;

%set_portfolio_root();

options dlcreatedir;
libname out "&reference_results";
libname out clear;
options nodlcreatedir;

%put NOTE: portfolio_root    = &portfolio_root;
%put NOTE: reference_root    = &reference_root;
%put NOTE: reference_results = &reference_results;
