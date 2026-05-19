/* Missing data sensitivity analysis, safety summary, TLF output, and QC checks. */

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
    file="05_missing_safety_tlf_qc.html"
    style=htmlblue;

title "Month 12 Missing MRI Profile";

data month12;
    set psydat.anl_long;
    where VISIT = "Month 12";
    SEX_MALE = (SEX = "Male");
    SITE_B = (SITE = "Site B");
    SITE_C = (SITE = "Site C");
run;

proc freq data=month12;
    tables GROUP*MISS_REASON / missing nocol nopercent;
run;

proc mi data=month12 nimpute=0;
    var HIPPO_TOT AGE TIV PSYCHOSIS SEX_MALE NONRIGHT SITE_B SITE_C;
run;

title "Multiple Imputation for Month 12 Hippocampal Volume";

proc mi data=month12 out=psydat.mi_month12 seed=20260512 nimpute=20;
    fcs reg(HIPPO_TOT);
    var HIPPO_TOT AGE TIV PSYCHOSIS SEX_MALE NONRIGHT SITE_B SITE_C;
run;

ods output ParameterEstimates=psydat.complete_case_reg_parameters;

title "Complete Case Month 12 Model";

proc reg data=month12;
    where not missing(HIPPO_TOT);
    model HIPPO_TOT = PSYCHOSIS AGE SEX_MALE TIV NONRIGHT SITE_B SITE_C / clb;
run;
quit;

ods output ParameterEstimates=psydat.mi_reg_parameters;

proc reg data=psydat.mi_month12;
    by _Imputation_;
    model HIPPO_TOT = PSYCHOSIS AGE SEX_MALE TIV NONRIGHT SITE_B SITE_C;
run;
quit;

data psydat.mi_reg_parameters;
    set psydat.mi_reg_parameters;
    Parameter = Variable;
run;

title "MIANALYZE Summary for Month 12 Model";

ods output ParameterEstimates=psydat.mi_mianalyze_parameters;

proc mianalyze parms=psydat.mi_reg_parameters;
    modeleffects Intercept PSYCHOSIS AGE SEX_MALE TIV NONRIGHT SITE_B SITE_C;
run;

title "Safety Subject-Level Summary Dataset";

proc sql;
    create table ae_subject_flags as
    select p.USUBJID, p.GROUP, p.DOSEGRP,
           max(case when a.USUBJID is not null then 1 else 0 end) as ANY_AE,
           max(coalesce(a.AE_SERIOUS, 0)) as SERIOUS_AE,
           max(coalesce(a.AE_SEVERE, 0)) as SEVERE_AE,
           max(coalesce(a.AE_RELATED, 0)) as RELATED_AE
    from psydat.anl_patients as p
    left join psydat.adae as a
        on p.USUBJID = a.USUBJID
    group by p.USUBJID, p.GROUP, p.DOSEGRP;
quit;

data psydat.ae_subject_flags;
    set ae_subject_flags;
run;

data patient_report;
    set psydat.anl_patients;
run;

title "Adverse Event Summary by Dose Group";

proc freq data=psydat.ae_subject_flags;
    tables DOSEGRP*(ANY_AE SERIOUS_AE SEVERE_AE RELATED_AE) / chisq norow nocol;
run;

title "Adverse Event Preferred Term by Dose Group";

proc freq data=psydat.adae;
    tables DOSEGRP*AEDECOD / norow nocol nopercent;
run;

title "TLF PDF: Psychosis Brain Volume Portfolio Tables";

ods pdf file="&result_dir/psychosis_brain_volume_tlf.pdf" style=sasweb startpage=no;

title1 "Table 1. Baseline Continuous Characteristics";
proc report data=psydat.anl_base nowd headline headskip;
    column GROUP AGE,(n mean std) TIV,(mean std) HIPPO_TOT,(mean std) TBV,(mean std);
    define GROUP / group "Clinical Group";
    define AGE / analysis "Age";
    define TIV / analysis "TIV";
    define HIPPO_TOT / analysis "Hippocampal Volume";
    define TBV / analysis "Total Brain Volume";
run;

title1 "Table 2. Medication Exposure and Brain Volume among Patients";
proc report data=patient_report nowd headline headskip;
    column DOSEGRP CPZEQ,(n mean std) MEDDUR,(mean std) HIPPO_TOT,(mean std);
    define DOSEGRP / group "Dose Group";
    define CPZEQ / analysis "CPZ Dose";
    define MEDDUR / analysis "Medication Duration";
    define HIPPO_TOT / analysis "Hippocampal Volume";
run;

title1 "Table 3. Adverse Event Summary";
proc report data=psydat.ae_subject_flags nowd headline headskip;
    column DOSEGRP ANY_AE SERIOUS_AE SEVERE_AE RELATED_AE;
    define DOSEGRP / group "Dose Group";
    define ANY_AE / analysis mean "Any AE Proportion";
    define SERIOUS_AE / analysis mean "Serious AE Proportion";
    define SEVERE_AE / analysis mean "Severe AE Proportion";
    define RELATED_AE / analysis mean "Related AE Proportion";
run;

title1 "Listing 1. Subject-Level Adverse Event Listing";
proc report data=psydat.adae nowd headline headskip;
    column USUBJID GROUP DOSEGRP AESEQ AEDECOD AESEV AESER AEREL ASTDY AENDY;
    define USUBJID / order "Subject";
    define GROUP / display "Group";
    define DOSEGRP / display "Dose Group";
    define AESEQ / display "AE Seq";
    define AEDECOD / display "Adverse Event";
run;

ods pdf close;

title "QC: Duplicate and Derived Variable Checks";

proc sort data=psydat.adsl out=qc_adsl nodupkey dupout=psydat.qc_dup_subjects;
    by USUBJID;
run;

data psydat.admri_qc_reported;
    set psydat.admri;
    keep USUBJID VISITN HIPPO_TOT ASYM_HIPPO;
run;

data psydat.admri_qc_recalc;
    set psydat.admri;
    if nmiss(HIPPO_L, HIPPO_R) = 0 then HIPPO_TOT = HIPPO_L + HIPPO_R;
    else HIPPO_TOT = .;

    if not missing(HIPPO_TOT) and HIPPO_TOT ne 0 then
        ASYM_HIPPO = (HIPPO_L - HIPPO_R) / HIPPO_TOT;
    else ASYM_HIPPO = .;

    keep USUBJID VISITN HIPPO_TOT ASYM_HIPPO;
run;

proc sort data=psydat.admri_qc_reported;
    by USUBJID VISITN;
run;

proc sort data=psydat.admri_qc_recalc;
    by USUBJID VISITN;
run;

proc compare base=psydat.admri_qc_reported
             compare=psydat.admri_qc_recalc
             criterion=1e-8 method=absolute;
    id USUBJID VISITN;
run;

title "QC: Subject Counts by Dataset";

proc sql;
    create table psydat.qc_subject_counts as
    select "ADSL" as DATASET length=12, count(distinct USUBJID) as N_SUBJECTS from psydat.adsl
    union all
    select "ADMRI", count(distinct USUBJID) from psydat.admri
    union all
    select "ADTTE", count(distinct USUBJID) from psydat.adtte
    union all
    select "ADAE", count(distinct USUBJID) from psydat.adae;
quit;

proc print data=psydat.qc_subject_counts noobs;
run;

ods html close;
title;

proc export data=psydat.mi_mianalyze_parameters
    outfile="&result_dir/mi_mianalyze_parameters.csv"
    dbms=csv replace;
run;

proc export data=psydat.ae_subject_flags
    outfile="&result_dir/ae_subject_flags.csv"
    dbms=csv replace;
run;

proc export data=psydat.qc_subject_counts
    outfile="&result_dir/qc_subject_counts.csv"
    dbms=csv replace;
run;
