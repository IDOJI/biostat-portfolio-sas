/* Longitudinal trajectory appendix: MMRM, trend models, visit-level AE GEE,
   and two-visit ANCOVA using the unified psychosis MRI project data.

   This file absorbs the focused longitudinal project so the portfolio has one
   psychosis MRI case study instead of two overlapping projects.
*/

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
    file="07_longitudinal_mmrm_gee.html"
    style=htmlblue;

title "Longitudinal Appendix Dataset Preparation";

data psydat.admri_time;
    set psydat.anl_long;
    TIME_M = VISITN / 6;
    TIME_M2 = TIME_M * TIME_M;
    label
        TIME_M = "Visit time in 6-month units"
        TIME_M2 = "Squared visit time in 6-month units";
run;

proc sql;
    create table psydat.two_visit_change as
    select b.USUBJID, b.GROUP, b.PSY_STATUS, b.PSYCHOSIS, b.AGE, b.SEX,
           b.HAND, b.NONRIGHT, b.SITE, b.TIV, b.ILLDUR, b.MEDDUR, b.CPZEQ,
           b.DOSEGRP, b.HIPPO_TOT as BASE_HIPPO_TOT,
           m12.HIPPO_TOT as M12_HIPPO_TOT,
           m12.HIPPO_TOT - b.HIPPO_TOT as CHG_HIPPO_M12
    from psydat.anl_base as b
    left join psydat.anl_long as m12
        on b.USUBJID = m12.USUBJID and m12.VISITN = 12;

    create table psydat.ae_visit as
    select m.USUBJID, m.GROUP, m.PSY_STATUS, m.PSYCHOSIS, m.VISIT, m.VISITN,
           m.AGE, m.SEX, m.HAND, m.NONRIGHT, m.SITE, m.TIV, m.ILLDUR,
           m.MEDDUR, m.CPZEQ, m.DOSEGRP,
           max(case
               when a.USUBJID is not null and
                    ((m.VISITN = 0 and a.ASTDY <= 30) or
                     (m.VISITN = 6 and a.ASTDY > 30 and a.ASTDY <= 210) or
                     (m.VISITN = 12 and a.ASTDY > 210))
               then 1 else 0 end) as AE_YN
    from psydat.anl_long as m
    left join psydat.adae as a
        on m.USUBJID = a.USUBJID
    where m.PSYCHOSIS = 1
    group by m.USUBJID, m.GROUP, m.PSY_STATUS, m.PSYCHOSIS, m.VISIT, m.VISITN,
             m.AGE, m.SEX, m.HAND, m.NONRIGHT, m.SITE, m.TIV, m.ILLDUR,
             m.MEDDUR, m.CPZEQ, m.DOSEGRP
    order by USUBJID, VISITN;
quit;

%macro run_mmrm(outcome=, label=);
    title "MMRM: &label";
    title2 "Fixed effects include GROUP, VISIT, GROUP*VISIT, AGE, SEX, HAND, TIV, and SITE";

    ods output
        Tests3=psydat.&outcome._mmrm_tests3
        SolutionF=psydat.&outcome._mmrm_solution
        LSMeans=psydat.&outcome._mmrm_lsmeans
        Diffs=psydat.&outcome._mmrm_diffs
        FitStatistics=psydat.&outcome._mmrm_fitstats;

    proc mixed data=psydat.anl_long method=reml plots=residualpanel;
        where not missing(&outcome);
        class USUBJID GROUP VISIT SEX HAND SITE;
        model &outcome = GROUP VISIT GROUP*VISIT AGE SEX HAND TIV SITE
            / solution ddfm=kr;
        repeated VISIT / subject=USUBJID type=un r rcorr;
        lsmeans GROUP*VISIT / diff cl slice=GROUP slice=VISIT;
    run;
%mend run_mmrm;

ods exclude ClassLevels;

%run_mmrm(outcome=HIPPO_TOT, label=Total hippocampal volume);
%run_mmrm(outcome=TBV, label=Total brain volume);
%run_mmrm(outcome=VENTRICLE, label=Lateral ventricle volume);

ods exclude none;

title "Linear and Quadratic Time Trend Mixed Model";
title2 "Quadratic term is descriptive because the synthetic study has 3 MRI visits";

ods output
    Tests3=psydat.longitudinal_trend_tests3
    SolutionF=psydat.longitudinal_trend_solution
    FitStatistics=psydat.longitudinal_trend_fitstats;

proc mixed data=psydat.admri_time method=reml plots=residualpanel;
    where not missing(HIPPO_TOT);
    class USUBJID GROUP SEX HAND SITE;
    model HIPPO_TOT =
        GROUP TIME_M TIME_M2
        GROUP*TIME_M GROUP*TIME_M2
        AGE SEX HAND TIV SITE
        / solution ddfm=kr;
    random intercept / subject=USUBJID;
run;

title "Patient-Only Medication Exposure Mixed Model";
title2 "Healthy controls are excluded because medication dose is missing, not zero exposure";

ods output
    Tests3=psydat.longitudinal_med_tests3
    SolutionF=psydat.longitudinal_med_solution
    FitStatistics=psydat.longitudinal_med_fitstats;

proc mixed data=psydat.anl_long method=reml plots=residualpanel;
    where PSYCHOSIS = 1 and not missing(HIPPO_TOT) and not missing(CPZEQ);
    class USUBJID GROUP VISIT SEX HAND SITE;
    model HIPPO_TOT =
        GROUP VISIT CPZEQ MEDDUR ILLDUR
        AGE SEX HAND TIV SITE
        / solution ddfm=kr;
    repeated VISIT / subject=USUBJID type=un;
run;

title "Visit-Level Adverse Event GEE among Psychosis Patients";
title2 "Event records are summarized into approximate visit windows for repeated binary safety modeling";

ods output
    GEEEmpPEst=psydat.ae_visit_gee_parameter_estimates
    Type3=psydat.ae_visit_gee_type3
    LSMeans=psydat.ae_visit_gee_lsmeans
    Diffs=psydat.ae_visit_gee_diffs;

proc genmod data=psydat.ae_visit descending;
    class USUBJID DOSEGRP(ref="Low dose") VISIT(ref="Baseline") SEX HAND / param=ref;
    model AE_YN = DOSEGRP VISIT DOSEGRP*VISIT AGE SEX HAND
        / dist=bin link=logit type3;
    repeated subject=USUBJID / type=exch corrw;
    lsmeans DOSEGRP*VISIT / ilink diff cl;
run;

title "Two-Visit Change-Score ANCOVA: Baseline to Month 12";
title2 "Included to contrast a final change analysis with the richer 3-visit trajectory model";

ods output
    ModelANOVA=psydat.two_visit_ancova_anova
    ParameterEstimates=psydat.two_visit_ancova_parameters
    LSMeans=psydat.two_visit_ancova_lsmeans
    Diffs=psydat.two_visit_ancova_diffs;

proc glm data=psydat.two_visit_change;
    where not missing(CHG_HIPPO_M12);
    class GROUP SEX HAND SITE;
    model CHG_HIPPO_M12 =
        GROUP BASE_HIPPO_TOT AGE SEX HAND TIV SITE
        / solution;
    lsmeans GROUP / pdiff cl;
run;
quit;

title "LS Mean Trajectory Plot: Total Hippocampal Volume";

ods graphics / imagename="figure_07_hippo_lsmean_trajectory"
    imagefmt=png width=7in height=4.5in;

proc sgplot data=psydat.HIPPO_TOT_mmrm_lsmeans;
    series x=VISIT y=Estimate / group=GROUP markers lineattrs=(thickness=2);
    highlow x=VISIT low=Lower high=Upper / group=GROUP transparency=0.35;
    xaxis discreteorder=data label="Visit";
    yaxis label="Adjusted LS mean total hippocampal volume";
run;

proc export data=psydat.HIPPO_TOT_mmrm_tests3
    outfile="&result_dir/longitudinal_hippo_mmrm_tests3.csv"
    dbms=csv replace;
run;

proc export data=psydat.HIPPO_TOT_mmrm_lsmeans
    outfile="&result_dir/longitudinal_hippo_visit_lsmeans.csv"
    dbms=csv replace;
run;

proc export data=psydat.longitudinal_trend_tests3
    outfile="&result_dir/longitudinal_quadratic_trend_tests3.csv"
    dbms=csv replace;
run;

proc export data=psydat.longitudinal_med_tests3
    outfile="&result_dir/longitudinal_medication_model_tests3.csv"
    dbms=csv replace;
run;

proc export data=psydat.ae_visit_gee_type3
    outfile="&result_dir/longitudinal_ae_visit_gee_type3.csv"
    dbms=csv replace;
run;

proc export data=psydat.two_visit_ancova_lsmeans
    outfile="&result_dir/longitudinal_two_visit_ancova_lsmeans.csv"
    dbms=csv replace;
run;

ods html close;
title;
