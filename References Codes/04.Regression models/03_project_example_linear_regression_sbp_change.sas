/* Linear regression for continuous clinical outcome change. */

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

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/efficacy.csv"
    out=efficacy dbms=csv replace;
    guessingrows=max;
run;

proc sort data=adsl; by subject_id; run;
proc sort data=efficacy; by subject_id; run;

data week24;
    merge adsl efficacy(where=(week=24));
    by subject_id;
    sbp_change = sbp - baseline_sbp;
run;

ods html path="&reference_results"
    file="linear_regression_sbp_change.html" style=htmlblue;

title "Adjusted Linear Regression: Week 24 SBP Change";

proc glm data=week24 plots=diagnostics;
    class arm sex site;
    model sbp_change = arm baseline_sbp age sex bmi site / solution clparm;
    lsmeans arm / pdiff cl;
run;
quit;

ods html close;
title;
