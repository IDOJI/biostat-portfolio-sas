/* Risk classification with logistic regression and ROC assessment. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

proc import datafile="&portfolio_root/data/synthetic_screening/classification.csv"
    out=screening dbms=csv replace;
    guessingrows=max;
run;

ods html path="&portfolio_root/results/04_classification"
    file="logistic_classifier_roc.html" style=htmlblue;

title "Screening Classification Model";

proc logistic data=screening descending plots(only)=(roc effect);
    model case_status = age bmi smoker prior_event biomarker / lackfit outroc=roc_points;
    score data=screening out=scored fitstat;
run;

data classification_metrics;
    set scored;
    predicted_case = (P_1 >= 0.50);
run;

proc freq data=classification_metrics;
    tables case_status*predicted_case / norow nocol;
run;

proc export data=classification_metrics
    outfile="&portfolio_root/results/04_classification/scored_classification.csv"
    dbms=csv replace;
run;

ods html close;
title;
