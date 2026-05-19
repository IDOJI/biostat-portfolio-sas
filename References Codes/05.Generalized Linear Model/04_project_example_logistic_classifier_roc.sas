/* Risk classification with logistic regression and ROC assessment. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

proc import datafile="&portfolio_root/data/synthetic_screening/classification.csv"
    out=screening dbms=csv replace;
    guessingrows=max;
run;

ods html path="&reference_results"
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
    outfile="&reference_results/scored_classification.csv"
    dbms=csv replace;
run;

ods html close;
title;
