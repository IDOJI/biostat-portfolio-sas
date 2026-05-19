/* Import synthetic CSV files and prepare analysis-ready datasets. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_brain_volume_analysis);

ods html path="&result_dir"
    file="01_import_and_prepare_adam.html"
    style=htmlblue;

title "Import Synthetic Psychosis MRI CSV Files";

proc import datafile="&adsl_csv"
    out=raw_adsl dbms=csv replace;
    guessingrows=max;
run;

proc import datafile="&admri_csv"
    out=raw_admri dbms=csv replace;
    guessingrows=max;
run;

proc import datafile="&adtte_csv"
    out=raw_adtte dbms=csv replace;
    guessingrows=max;
run;

proc import datafile="&adae_csv"
    out=raw_adae dbms=csv replace;
    guessingrows=max;
run;

proc contents data=raw_adsl out=psydat.contents_adsl noprint;
run;

proc contents data=raw_admri out=psydat.contents_admri noprint;
run;

proc contents data=raw_adtte out=psydat.contents_adtte noprint;
run;

proc contents data=raw_adae out=psydat.contents_adae noprint;
run;

title "Duplicate Subject Check";

proc sort data=raw_adsl out=adsl_sorted nodupkey dupout=psydat.qc_dup_adsl;
    by USUBJID;
run;

proc sort data=raw_admri out=admri_sorted nodupkey dupout=psydat.qc_dup_admri;
    by USUBJID VISITN;
run;

title "Subject-Level Analysis Dataset";

data psydat.adsl;
    set adsl_sorted;
    length PSY_STATUS $20;

    if GROUP = "Healthy control" then do;
        PSYCHOSIS = 0;
        PSY_STATUS = "Healthy control";
    end;
    else do;
        PSYCHOSIS = 1;
        PSY_STATUS = "Psychosis spectrum";
    end;

    if HAND in ("Left", "Mixed") then NONRIGHT = 1;
    else if HAND = "Right" then NONRIGHT = 0;

    if PSYCHOSIS = 1 and not missing(CPZEQ) and not missing(MEDDUR) then
        CUM_CPZ = CPZEQ * MEDDUR;
    else CUM_CPZ = .;

    label
        USUBJID = "Unique subject identifier"
        GROUP = "Clinical group"
        PSYCHOSIS = "Psychosis status"
        PSY_STATUS = "Healthy versus psychosis status"
        AGE = "Age at baseline"
        SEX = "Sex"
        HAND = "Handedness"
        NONRIGHT = "Left or mixed handedness flag"
        SITE = "MRI site"
        TIV = "Total intracranial volume"
        ILLDUR = "Illness duration in years"
        MEDDUR = "Medication duration in years"
        CPZEQ = "Chlorpromazine-equivalent dose"
        CUM_CPZ = "Cumulative CPZ-equivalent exposure";
    format PSYCHOSIS psychf. NONRIGHT nonrightf.;
run;

title "MRI Analysis Dataset with Derived Variables";

data admri_derived;
    set admri_sorted;
    by USUBJID VISITN;
    retain BASE_HIPPO_TOT;

    HIPPO_TOT_RAW = HIPPO_TOT;
    ASYM_HIPPO_RAW = ASYM_HIPPO;
    CHG_HIPPO_RAW = CHG_HIPPO;

    if nmiss(HIPPO_L, HIPPO_R) = 0 then HIPPO_TOT = HIPPO_L + HIPPO_R;
    else HIPPO_TOT = .;

    if not missing(HIPPO_TOT) and HIPPO_TOT ne 0 then
        ASYM_HIPPO = (HIPPO_L - HIPPO_R) / HIPPO_TOT;
    else ASYM_HIPPO = .;

    if first.USUBJID then BASE_HIPPO_TOT = .;
    if VISITN = 0 then BASE_HIPPO_TOT = HIPPO_TOT;

    if not missing(HIPPO_TOT) and not missing(BASE_HIPPO_TOT) then
        CHG_HIPPO = HIPPO_TOT - BASE_HIPPO_TOT;
    else CHG_HIPPO = .;

    label
        HIPPO_TOT = "Total hippocampal volume"
        ASYM_HIPPO = "Hippocampal asymmetry index"
        CHG_HIPPO = "Change from baseline in total hippocampal volume"
        PALLIDUM = "Pallidum volume"
        VENTRICLE = "Lateral ventricle volume"
        TBV = "Total brain volume";
run;

proc sql;
    create table psydat.admri as
    select m.*, a.GROUP, a.PSY_STATUS, a.PSYCHOSIS, a.AGE, a.SEX, a.HAND,
           a.NONRIGHT, a.SITE, a.TIV, a.ILLDUR, a.MEDDUR, a.CPZEQ,
           a.CUM_CPZ, a.DOSEGRP
    from admri_derived as m
    left join psydat.adsl as a
        on m.USUBJID = a.USUBJID
    order by m.USUBJID, m.VISITN;

    create table baseline_mri as
    select USUBJID,
           HIPPO_TOT as BASE_HIPPO_TOT,
           HIPPO_L as BASE_HIPPO_L,
           HIPPO_R as BASE_HIPPO_R,
           ASYM_HIPPO as BASE_ASYM_HIPPO,
           PALLIDUM as BASE_PALLIDUM,
           VENTRICLE as BASE_VENTRICLE,
           TBV as BASE_TBV
    from psydat.admri
    where VISITN = 0;

    create table psydat.anl_base as
    select a.*, b.BASE_HIPPO_TOT as HIPPO_TOT,
           b.BASE_HIPPO_L as HIPPO_L,
           b.BASE_HIPPO_R as HIPPO_R,
           b.BASE_ASYM_HIPPO as ASYM_HIPPO,
           b.BASE_PALLIDUM as PALLIDUM,
           b.BASE_VENTRICLE as VENTRICLE,
           b.BASE_TBV as TBV
    from psydat.adsl as a
    left join baseline_mri as b
        on a.USUBJID = b.USUBJID;

    create table psydat.anl_patients as
    select *
    from psydat.anl_base
    where PSYCHOSIS = 1;

    create table psydat.anl_long as
    select *
    from psydat.admri;
quit;

title "Time-to-Event Dataset";

data psydat.adtte;
    set raw_adtte;
    HIPPO_100 = HIPPO_TOT / 100;
    label
        TIME = "Time to relapse or censoring in months"
        CNSR = "Censoring flag"
        EVENT = "Relapse or hospitalization event flag"
        HIPPO_100 = "Baseline hippocampal volume per 100 units";
    format CNSR cnsrf.;
run;

title "Adverse Event Dataset";

data psydat.adae;
    set raw_adae;
    length AE_SERIOUS AE_RELATED AE_SEVERE 8;
    AE_SERIOUS = (AESER = "Y");
    AE_RELATED = (AEREL = "Related");
    AE_SEVERE = (AESEV = "Severe");
    label
        AE_SERIOUS = "Serious adverse event flag"
        AE_RELATED = "Medication-related adverse event flag"
        AE_SEVERE = "Severe adverse event flag";
run;

title "Medication Exposure Sanity Check";

proc freq data=psydat.adsl;
    tables GROUP*DOSEGRP GROUP*PSY_STATUS / missing;
run;

proc means data=psydat.adsl n nmiss mean std min p25 median p75 max;
    class GROUP;
    var AGE TIV ILLDUR MEDDUR CPZEQ CUM_CPZ;
run;

title "MRI Missingness by Visit and Group";

proc freq data=psydat.admri;
    tables GROUP*VISIT*MISS_REASON / missing nocol nopercent;
run;

ods html close;
title;

proc export data=psydat.anl_base
    outfile="&result_dir/analysis_baseline_dataset.csv"
    dbms=csv replace;
run;

proc export data=psydat.anl_patients
    outfile="&result_dir/analysis_patient_dataset.csv"
    dbms=csv replace;
run;

