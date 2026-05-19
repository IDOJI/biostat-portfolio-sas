/* Baseline table by treatment arm. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/adsl.csv"
    out=adsl dbms=csv replace;
    guessingrows=max;
run;

ods html path="&reference_results"
    file="baseline_table.html" style=htmlblue;

title "Baseline Characteristics by Treatment Arm";

proc tabulate data=adsl format=8.1;
    class arm sex site;
    var age bmi baseline_sbp baseline_hba1c;
    table
        age bmi baseline_sbp baseline_hba1c,
        arm*(n mean std median min max);
run;

proc freq data=adsl;
    tables arm*(sex site) / chisq norow nocol nopercent;
run;

ods html close;
title;
