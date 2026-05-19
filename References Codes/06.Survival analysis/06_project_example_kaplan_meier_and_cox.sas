/* Kaplan-Meier curves and Cox proportional hazards model. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

proc import datafile="&portfolio_root/data/synthetic_survival/time_to_event.csv"
    out=ttee dbms=csv replace;
    guessingrows=max;
run;

ods html path="&reference_results"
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
