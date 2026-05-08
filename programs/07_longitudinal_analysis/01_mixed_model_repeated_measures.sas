/* Mixed model for repeated measures in a longitudinal clinical outcome. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

proc import datafile="&portfolio_root/data/synthetic_longitudinal/repeated_measures.csv"
    out=longitudinal dbms=csv replace;
    guessingrows=max;
run;

ods html path="&portfolio_root/results/07_longitudinal_analysis"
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
