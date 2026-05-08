/* Baseline table by treatment arm. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/adsl.csv"
    out=adsl dbms=csv replace;
    guessingrows=max;
run;

ods html path="&portfolio_root/results/02_descriptive_tables"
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
