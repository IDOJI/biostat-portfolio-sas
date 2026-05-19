/* Mixed model for repeated measures in a longitudinal clinical outcome. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

proc import datafile="&portfolio_root/data/synthetic_longitudinal/repeated_measures.csv"
    out=longitudinal dbms=csv replace;
    guessingrows=max;
run;

ods html path="&reference_results"
    file="mixed_model_repeated_measures.html" style=htmlblue;

title "Mixed Model Repeated Measures: Quality Score";

proc mixed data=longitudinal method=reml plots=studentpanel;
    class subject_id arm visit_month;
    model quality_score = arm visit_month arm*visit_month / solution ddfm=kr;
    repeated visit_month / subject=subject_id type=cs;
    lsmeans arm*visit_month / diff cl;
run;

ods html close;
title;
