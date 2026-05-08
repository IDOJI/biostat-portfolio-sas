/* Linear regression for continuous clinical outcome change. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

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

ods html path="&portfolio_root/results/03_regression_models"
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
