/* Kaplan-Meier curves and Cox proportional hazards model. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

proc import datafile="&portfolio_root/data/synthetic_survival/time_to_event.csv"
    out=ttee dbms=csv replace;
    guessingrows=max;
run;

ods html path="&portfolio_root/results/05_survival_analysis"
    file="kaplan_meier_and_cox.html" style=htmlblue;

title "Kaplan-Meier Analysis by Treatment Arm";

proc lifetest data=ttee plots=survival(atrisk);
    time time_months*event(0);
    strata arm / test=logrank;
run;

title "Cox Proportional Hazards Model";

proc phreg data=ttee plots(overlay)=survival;
    class arm(ref="Control") stage(ref="I") / param=ref;
    model time_months*event(0) = arm age stage / ties=efron rl;
    hazardratio arm;
run;

ods html close;
title;
