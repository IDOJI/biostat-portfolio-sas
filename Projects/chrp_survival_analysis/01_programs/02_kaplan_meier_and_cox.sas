/* Kaplan-Meier, log-rank, and Cox PH analysis for the CHR-P survival module. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(chrp_survival_analysis);

%macro ensure_adtte();
    %if not %sysfunc(exist(chrpdat.chrp_adtte)) %then %do;
        %include "&program_dir/01_prepare_chrp_adtte.sas";
    %end;
%mend;

%ensure_adtte();

ods html path="&result_dir"
    file="chrp_kaplan_meier_and_cox.html"
    style=htmlblue;

title "CHR-P Transition-Free Survival by Site";

ods output ProductLimitEstimates=chrpdat.km_product_limit
           HomTests=chrpdat.logrank_test
           Quartiles=chrpdat.km_quartiles;

proc lifetest data=chrpdat.chrp_adtte
    plots=survival(atrisk cb=hw)
    timelist=1 2 3 5 10
    reduceout
    outsurv=chrpdat.km_survival_estimates;
    time AVAL*CNSR(1);
    strata SITE / test=logrank;
run;

title "CHR-P Cox Proportional Hazards Model";

ods output ParameterEstimates=chrpdat.cox_parameter_estimates
           HazardRatios=chrpdat.cox_hazard_ratios;

proc phreg data=chrpdat.chrp_adtte plots(overlay)=survival;
    class SITE(ref="Cohort_B") SEX(ref="Female") / param=ref;
    model AVAL*CNSR(1) = SITE AGE SEX / ties=efron rl;
    hazardratio SITE / cl=wald;
run;

ods html close;
title;

proc export data=chrpdat.km_quartiles
    outfile="&result_dir/chrp_km_quartiles.csv"
    dbms=csv
    replace;
run;

proc export data=chrpdat.km_survival_estimates
    outfile="&result_dir/chrp_km_survival_estimates.csv"
    dbms=csv
    replace;
run;

proc export data=chrpdat.logrank_test
    outfile="&result_dir/chrp_logrank_test.csv"
    dbms=csv
    replace;
run;

proc export data=chrpdat.cox_parameter_estimates
    outfile="&result_dir/chrp_cox_parameter_estimates.csv"
    dbms=csv
    replace;
run;

proc export data=chrpdat.cox_hazard_ratios
    outfile="&result_dir/chrp_cox_hazard_ratios.csv"
    dbms=csv
    replace;
run;
