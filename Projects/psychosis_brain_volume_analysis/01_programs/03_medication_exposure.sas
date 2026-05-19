/* Patient-only medication exposure secondary analysis. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_brain_volume_analysis);

%macro ensure_prepared();
    %if not %sysfunc(exist(psydat.anl_patients)) %then %do;
        %include "&program_dir/01_import_and_prepare_adam.sas";
    %end;
%mend;

%ensure_prepared();

ods html path="&result_dir"
    file="03_medication_exposure.html"
    style=htmlblue;

title "Secondary Analysis: Medication Exposure among Psychosis Patients";

ods output ParameterEstimates=psydat.medication_parameter_estimates
           OverallANOVA=psydat.medication_overall_anova;

proc glm data=psydat.anl_patients plots=diagnostics;
    class GROUP SEX HAND SITE;
    model HIPPO_TOT = CPZEQ MEDDUR ILLDUR AGE SEX HAND TIV SITE GROUP
        / solution clparm;
run;
quit;

title "Figure 2. Medication Dose and Hippocampal Volume among Patients";

proc sgplot data=psydat.anl_patients;
    reg x=CPZEQ y=HIPPO_TOT / group=GROUP;
    xaxis label="CPZ-equivalent dose";
    yaxis label="Total hippocampal volume";
run;

ods html close;
title;

proc export data=psydat.medication_parameter_estimates
    outfile="&result_dir/medication_parameter_estimates.csv"
    dbms=csv replace;
run;

