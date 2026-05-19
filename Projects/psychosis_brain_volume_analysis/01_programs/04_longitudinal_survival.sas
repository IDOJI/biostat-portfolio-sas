/* Longitudinal mixed model and relapse-free survival analysis. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_brain_volume_analysis);

%macro ensure_prepared();
    %if not %sysfunc(exist(psydat.anl_long)) %then %do;
        %include "&program_dir/01_import_and_prepare_adam.sas";
    %end;
%mend;

%ensure_prepared();

ods html path="&result_dir"
    file="04_longitudinal_survival.html"
    style=htmlblue;

title "Longitudinal Model: Hippocampal Volume over 12 Months";

ods output SolutionF=psydat.mixed_solution
           LSMeans=psydat.mixed_lsmeans
           Diffs=psydat.mixed_diffs;

proc mixed data=psydat.anl_long method=reml plots=studentpanel;
    where not missing(HIPPO_TOT);
    class USUBJID GROUP VISIT SEX HAND SITE;
    model HIPPO_TOT = GROUP VISIT GROUP*VISIT AGE SEX HAND TIV SITE
        / solution ddfm=kr;
    repeated VISIT / subject=USUBJID type=cs r rcorr;
    lsmeans GROUP*VISIT / diff cl;
run;

title "Kaplan-Meier Curve: Relapse-Free Survival by Dose Group";

ods output ProductLimitEstimates=psydat.km_product_limit
           HomTests=psydat.km_logrank
           Quartiles=psydat.km_quartiles;

proc lifetest data=psydat.adtte
    plots=survival(atrisk cb=hw)
    timelist=3 6 9 12
    outsurv=psydat.km_survival_estimates;
    where not missing(DOSEGRP);
    time TIME*CNSR(1);
    strata DOSEGRP / test=logrank;
run;

title "Cox Model: Brain Volume, Dose Group, and Relapse Risk";

ods output ParameterEstimates=psydat.cox_parameter_estimates
           HazardRatios=psydat.cox_hazard_ratios;

proc phreg data=psydat.adtte plots(overlay)=survival;
    where not missing(DOSEGRP);
    class GROUP(ref="First-episode psychosis") SEX(ref="Female")
          HAND(ref="Right") DOSEGRP(ref="Low dose") / param=ref;
    model TIME*CNSR(1) = HIPPO_100 DOSEGRP ILLDUR AGE SEX HAND GROUP
        / ties=efron rl;
    hazardratio HIPPO_100 / cl=wald;
    hazardratio DOSEGRP / cl=wald;
run;

title "Figure 3. Hippocampal Change over Time by Group";

proc sgplot data=psydat.anl_long;
    where not missing(HIPPO_TOT);
    vline VISIT / response=HIPPO_TOT group=GROUP stat=mean markers limitstat=stderr;
    xaxis label="MRI visit";
    yaxis label="Mean total hippocampal volume";
run;

ods html close;
title;

proc export data=psydat.mixed_solution
    outfile="&result_dir/longitudinal_mixed_solution.csv"
    dbms=csv replace;
run;

proc export data=psydat.km_logrank
    outfile="&result_dir/km_logrank.csv"
    dbms=csv replace;
run;

proc export data=psydat.cox_parameter_estimates
    outfile="&result_dir/cox_parameter_estimates.csv"
    dbms=csv replace;
run;
