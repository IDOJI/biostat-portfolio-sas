/* Baseline table, sample size calculation, and primary adjusted GLM. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_brain_volume_analysis);

%macro ensure_prepared();
    %if not %sysfunc(exist(psydat.anl_base)) %then %do;
        %include "&program_dir/01_import_and_prepare_adam.sas";
    %end;
%mend;

%ensure_prepared();

ods html path="&result_dir"
    file="02_baseline_sample_size_primary.html"
    style=htmlblue;

title "Table 1A. Baseline Continuous Characteristics by Clinical Group";

proc tabulate data=psydat.anl_base format=8.1;
    class GROUP;
    var AGE TIV HIPPO_TOT PALLIDUM VENTRICLE TBV;
    table AGE TIV HIPPO_TOT PALLIDUM VENTRICLE TBV,
          GROUP*(n mean std median min max);
run;

title "Table 1B. Baseline Categorical Characteristics by Clinical Group";

proc freq data=psydat.anl_base;
    tables GROUP*(SEX HAND SITE) / chisq norow nocol nopercent;
run;

title "Healthy Control versus Psychosis Spectrum Baseline Comparison";

proc ttest data=psydat.anl_base;
    class PSYCHOSIS;
    var AGE TIV HIPPO_TOT TBV;
    format PSYCHOSIS psychf.;
run;

title "Sample Size for Hippocampal Volume Difference";

proc power;
    twosamplemeans test=diff
        groupmeans = 0 | -0.46
        stddev = 1
        alpha = 0.05
        power = 0.80
        npergroup = .;
run;

title "Primary Analysis: Adjusted Psychosis Spectrum Difference in Hippocampal Volume";

ods output ParameterEstimates=psydat.primary_parameter_estimates
           OverallANOVA=psydat.primary_overall_anova
           LSMeans=psydat.primary_lsmeans
           Diffs=psydat.primary_lsmean_diffs;

proc glm data=psydat.anl_base plots=diagnostics;
    class PSY_STATUS SEX HAND SITE;
    model HIPPO_TOT = PSY_STATUS AGE SEX TIV HAND SITE / solution clparm;
    lsmeans PSY_STATUS / pdiff cl;
run;
quit;

title "Three-Group Adjusted Hippocampal Volume Comparison";

ods output LSMeans=psydat.group3_lsmeans
           Diffs=psydat.group3_lsmean_diffs;

proc glm data=psydat.anl_base plots=diagnostics;
    class GROUP SEX HAND SITE;
    model HIPPO_TOT = GROUP AGE SEX TIV HAND SITE / solution clparm;
    lsmeans GROUP / pdiff cl adjust=tukey;
run;
quit;

title "Figure 1. Baseline Hippocampal Volume by Group";

proc sgplot data=psydat.anl_base;
    vbox HIPPO_TOT / category=GROUP;
    yaxis label="Total hippocampal volume";
    xaxis label="Clinical group";
run;

ods html close;
title;

proc export data=psydat.primary_parameter_estimates
    outfile="&result_dir/primary_parameter_estimates.csv"
    dbms=csv replace;
run;

proc export data=psydat.primary_lsmean_diffs
    outfile="&result_dir/primary_lsmean_differences.csv"
    dbms=csv replace;
run;
