/* Import source CSV files and build baseline classification-ready features.

   Local SAS-note references used for style:
   - PROC IMPORT, PROC CONTENTS, PROC SORT, DATA step derivations, and PROC SQL
     joins from the Base Programming and Little SAS Book notes.
   - Macro include pattern mirrors the portfolio project layout.
*/

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);

ods html path="&result_dir"
    file="01_import_feature_engineering.html"
    style=htmlblue;

title "Import Synthetic Psychosis Spectrum Classification CSV Files";

proc import datafile="&adsl_csv"
    out=raw_adsl dbms=csv replace;
    guessingrows=max;
run;

proc import datafile="&admri_csv"
    out=raw_admri dbms=csv replace;
    guessingrows=max;
run;

title "Source Dataset Metadata";

proc contents data=raw_adsl out=pcsdat.contents_adsl noprint;
run;

proc contents data=raw_admri out=pcsdat.contents_admri noprint;
run;

title "Duplicate Key Checks";

proc sort data=raw_adsl out=adsl_sorted nodupkey dupout=pcsdat.qc_dup_adsl;
    by USUBJID;
run;

proc sort data=raw_admri out=admri_sorted nodupkey dupout=pcsdat.qc_dup_admri;
    by USUBJID VISITN;
run;

title "Subject-Level Dataset with Stratified Split";

data adsl_features;
    set adsl_sorted;
    length ROLE $8 GROUP_CLASS $8 PATIENT_LABEL $24;

    GROUP_CLASS = GROUP;
    PATIENT = (GROUP ne "HC");
    CHRONIC_FLAG = (GROUP = "Chronic");
    PATIENT_BIN = PATIENT;
    CHRONIC_BIN = CHRONIC_FLAG;
    NONRIGHT = (HAND in ("Left", "Mixed"));
    FEMALE = (SEX = "Female");
    SITE_B = (SITE = "Site B");
    SITE_C = (SITE = "Site C");

    if PATIENT then PATIENT_LABEL = "Psychosis spectrum";
    else PATIENT_LABEL = "Healthy control";

    RAND_SPLIT = ranuni(20260512);

    label
        GROUP_CLASS = "Unformatted clinical group target"
        PATIENT = "Psychosis spectrum patient flag"
        CHRONIC_FLAG = "Chronic psychosis flag among patients"
        PATIENT_BIN = "Unformatted binary psychosis-spectrum target"
        CHRONIC_BIN = "Unformatted binary chronic psychosis target"
        NONRIGHT = "Left or mixed handedness flag"
        FEMALE = "Female sex flag"
        SITE_B = "MRI acquisition site B flag"
        SITE_C = "MRI acquisition site C flag"
        RAND_SPLIT = "Random value for stratified split";

    format GROUP $groupf. PATIENT patientf. CHRONIC_FLAG chronicf.;
run;

proc sort data=adsl_features;
    by GROUP RAND_SPLIT;
run;

proc rank data=adsl_features groups=5 out=adsl_ranked;
    by GROUP;
    var RAND_SPLIT;
    ranks SPLIT_FOLD;
run;

data pcsdat.adsl;
    set adsl_ranked;
    if SPLIT_FOLD = 0 then ROLE = "VALIDATE";
    else ROLE = "TRAIN";
    format ROLE $rolef.;
run;

title "MRI Visit Feature Derivation";

data admri_features;
    set admri_sorted;
    HIPPO_ASYM = HIPPO_L - HIPPO_R;
    HIPPO_100 = HIPPO_TOT / 100;
    TBV_10 = TBV / 10;
    VENT_1000 = VENTRICLE / 1000;

    label
        HIPPO_ASYM = "Left minus right hippocampal volume"
        HIPPO_100 = "Total hippocampal volume per 100 units"
        TBV_10 = "Total brain volume per 10 units"
        VENT_1000 = "Lateral ventricle volume per 1000 units";
run;

proc sql;
    create table base_mri as
    select USUBJID,
           HIPPO_TOT as BASE_HIPPO_TOT,
           HIPPO_100 as BASE_HIPPO_100,
           TBV as BASE_TBV,
           TBV_10 as BASE_TBV_10,
           VENTRICLE as BASE_VENTRICLE,
           VENT_1000 as BASE_VENT_1000,
           HIPPO_ASYM as BASE_HIPPO_ASYM,
           HIPPO_ASYM / 100 as BASE_HIPPO_ASYM_100
    from admri_features
    where VISIT = "V0";

quit;

proc sql;
    create table pcsdat.admri as
    select m.*,
           a.ROLE,
           a.PATIENT,
           a.CHRONIC_FLAG,
           a.AGE,
           a.SEX,
           a.HAND,
           a.SITE,
           a.TIV
    from admri_features as m
    left join pcsdat.adsl as a
        on m.USUBJID = a.USUBJID
    order by m.USUBJID, m.VISITN;

    create table pcsdat.classification_features as
    select a.USUBJID,
           a.ROLE,
           a.GROUP,
           a.GROUP_CLASS,
           a.GROUP_LABEL,
           a.GROUPN,
           a.PATIENT,
           a.PATIENT_BIN,
           a.PATIENT_LABEL,
           a.CHRONIC_FLAG,
           a.CHRONIC_BIN,
           a.AGE,
           a.SEX,
           a.HAND,
           a.NONRIGHT,
           a.FEMALE,
           a.SITE,
           a.SITE_B,
           a.SITE_C,
           a.TIV,
           b.BASE_HIPPO_TOT,
           b.BASE_HIPPO_100,
           b.BASE_TBV,
           b.BASE_TBV_10,
           b.BASE_VENTRICLE,
           b.BASE_VENT_1000,
           b.BASE_HIPPO_ASYM,
           b.BASE_HIPPO_ASYM_100
    from pcsdat.adsl as a
    left join base_mri as b
        on a.USUBJID = b.USUBJID
    order by a.USUBJID;
quit;

data pcsdat.classification_features;
    set pcsdat.classification_features;
    length COMPLETE_BASELINE 8;

    PATIENT_BIN = PATIENT;
    CHRONIC_BIN = CHRONIC_FLAG;
    GROUP_CLASS = GROUP;

    COMPLETE_BASELINE = (nmiss(AGE, TIV, BASE_HIPPO_100, BASE_TBV_10,
        BASE_VENT_1000, BASE_HIPPO_ASYM_100) = 0);

    label
        COMPLETE_BASELINE = "Complete baseline classifier feature flag"
        GROUP_CLASS = "Unformatted clinical group target"
        PATIENT_BIN = "Unformatted binary psychosis-spectrum target"
        CHRONIC_BIN = "Unformatted binary chronic psychosis target";

    format GROUP $groupf. PATIENT patientf. CHRONIC_FLAG chronicf. ROLE $rolef.;
run;

title "Imported Row Counts and Split Counts";

proc sql;
    create table pcsdat.qc_row_counts as
    select "ADSL" as DATASET length=32, count(*) as ROWS from raw_adsl
    union all
    select "ADMRI", count(*) from raw_admri
    union all
    select "CLASSIFICATION_FEATURES", count(*) from pcsdat.classification_features;

    create table pcsdat.qc_split_counts as
    select GROUP, ROLE, count(*) as N
    from pcsdat.classification_features
    group by GROUP, ROLE
    order by GROUP, ROLE;
quit;

proc print data=pcsdat.qc_row_counts noobs;
run;

proc print data=pcsdat.qc_split_counts noobs;
run;

proc export data=pcsdat.qc_row_counts
    outfile="&result_dir/qc_01_imported_row_counts.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.qc_split_counts
    outfile="&result_dir/qc_02_train_validation_split.csv"
    dbms=csv replace;
run;

ods html close;
title;
