/* Logistic regression for binary treatment response. */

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
    hba1c_change = hba1c - baseline_hba1c;
    response = (hba1c_change <= -0.5);
run;

ods html path="&reference_results"
    file="logistic_regression_response.html" style=htmlblue;

title "Adjusted Logistic Regression: HbA1c Response";

proc logistic data=week24 descending plots(only)=roc;
    class arm(ref="Control") sex site / param=ref;
    model response = arm baseline_hba1c age sex bmi site / clodds=wald;
    oddsratio arm;
    output out=pred_response pred=predicted_probability;
run;

proc export data=pred_response
    outfile="&reference_results/predicted_response.csv"
    dbms=csv replace;
run;

ods html close;
title;
