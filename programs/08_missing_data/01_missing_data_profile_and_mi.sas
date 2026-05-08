/* Missing data profiling and multiple imputation workflow. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/adsl.csv"
    out=adsl dbms=csv replace;
    guessingrows=max;
run;

data adsl_missing;
    set adsl;
    if subject_id in ("S004", "S009") then bmi = .;
    if subject_id in ("S006") then baseline_hba1c = .;
run;

ods html path="&portfolio_root/results/08_missing_data"
    file="missing_data_profile_and_mi.html" style=htmlblue;

title "Missing Data Pattern";

proc mi data=adsl_missing nimpute=0;
    class arm sex site;
    var age bmi baseline_sbp baseline_hba1c;
run;

title "Multiple Imputation Example";

proc mi data=adsl_missing out=adsl_imputed seed=20260508 nimpute=20;
    class arm sex site;
    fcs reg(bmi baseline_hba1c);
    var age baseline_sbp bmi baseline_hba1c;
run;

proc means data=adsl_imputed mean std;
    class _imputation_;
    var bmi baseline_hba1c;
run;

ods html close;
title;
