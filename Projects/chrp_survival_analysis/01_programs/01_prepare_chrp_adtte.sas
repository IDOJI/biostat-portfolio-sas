/* Prepare an ADTTE-like CHR-P survival analysis dataset. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(chrp_survival_analysis);

%macro require_file(path);
    %if not %sysfunc(fileexist(%superq(path))) %then %do;
        %put ERROR: Required input file not found: %superq(path);
        %put ERROR: Run 01_programs/00_create_modified_analysis_data.R before running the SAS analysis.;
        %abort cancel;
    %end;
%mend;

%require_file(&source_data_csv);

proc import datafile="&source_data_csv"
    out=raw_chrp
    dbms=csv
    replace;
    guessingrows=max;
run;

proc contents data=raw_chrp varnum
    out=chrpdat.source_metadata(keep=name type length label format)
    noprint;
run;

data chrp_required_check;
    length required_name $32;
    input required_name $;
    datalines;
id
site
sex_num
age_exact_entry
days_followup
status_num
;
run;

proc sql;
    create table chrpdat.missing_required_columns as
    select a.required_name
    from chrp_required_check as a
    left join chrpdat.source_metadata as b
        on upcase(a.required_name) = upcase(b.name)
    where b.name is null;
quit;

data _null_;
    set chrpdat.missing_required_columns end=last;
    if _n_ = 1 then put "ERROR: Missing required CHR-P source variables:";
    put "ERROR: - " required_name;
    if last then abort cancel;
run;

data adtte_qc_source;
    set raw_chrp;
    length USUBJID $80 SITE $12 SEX $8 PARAMCD $8 PARAM $80 AVALU $8
           EVNTDESC $24 exclusion_reason $240;

    SITE = strip(vvalue(site));
    USUBJID = catx("-", SITE, strip(vvalue(id)));
    PARAMCD = "TTE";
    PARAM = "Time to transition to psychosis";
    AVALU = "YEARS";

    AGE = input(vvalue(age_exact_entry), best32.);
    SEXN = input(vvalue(sex_num), best32.);
    if SEXN = 0 then SEX = "Female";
    else if SEXN = 1 then SEX = "Male";
    else SEX = "Unknown";

    DAYS_FOLLOWUP_N = input(vvalue(days_followup), best32.);
    STATUS_N = input(vvalue(status_num), best32.);

    if missing(USUBJID) then exclusion_reason = catx("; ", exclusion_reason, "missing subject key");
    if missing(SITE) then exclusion_reason = catx("; ", exclusion_reason, "missing site");
    if missing(AGE) then exclusion_reason = catx("; ", exclusion_reason, "missing age_exact_entry");
    if missing(DAYS_FOLLOWUP_N) then exclusion_reason = catx("; ", exclusion_reason, "missing days_followup");
    if not missing(DAYS_FOLLOWUP_N) and DAYS_FOLLOWUP_N < 0 then exclusion_reason = catx("; ", exclusion_reason, "negative follow-up time");
    if missing(STATUS_N) then exclusion_reason = catx("; ", exclusion_reason, "missing status_num");
    if not missing(STATUS_N) and not (STATUS_N in (0, 1)) then exclusion_reason = catx("; ", exclusion_reason, "invalid status_num");

    AVAL = DAYS_FOLLOWUP_N / 365.25;
    EVENT = (STATUS_N = 1);
    CNSR = (STATUS_N = 0);

    if STATUS_N = 1 then EVNTDESC = "Transition";
    else if STATUS_N = 0 then EVNTDESC = "Right censored";
    else EVNTDESC = "Invalid";
run;

proc sort data=adtte_qc_source out=adtte_sorted;
    by USUBJID;
run;

proc sort data=adtte_sorted out=adtte_dedup nodupkey dupout=chrpdat.duplicate_subject_ids;
    by USUBJID;
run;

data chrpdat.chrp_adtte chrpdat.excluded_records;
    set adtte_dedup;
    if not missing(exclusion_reason) then output chrpdat.excluded_records;
    else output chrpdat.chrp_adtte;
run;

proc means data=chrpdat.chrp_adtte noprint;
    var AGE;
    output out=age_reference mean=AGE_MEAN std=AGE_SD;
run;

data chrpdat.chrp_adtte;
    if _n_ = 1 then set age_reference;
    set chrpdat.chrp_adtte;
    if AGE_SD > 0 then AGE_S = (AGE - AGE_MEAN) / (2 * AGE_SD);
    label USUBJID = "Unique Subject Identifier"
          SITE = "Analysis cohort"
          AVAL = "Analysis value"
          AVALU = "Analysis value unit"
          CNSR = "Censoring indicator, 1=censored"
          EVENT = "Event indicator, 1=transition"
          AGE = "Age at entry"
          AGE_S = "Age scaled by two SD"
          SEX = "Sex"
          EVNTDESC = "Event or censoring description";
run;

proc freq data=chrpdat.chrp_adtte;
    tables SITE*EVNTDESC SITE*SEX / missing;
run;

proc means data=chrpdat.chrp_adtte n nmiss min q1 median q3 max maxdec=2;
    class SITE;
    var AVAL AGE;
run;

proc sql;
    create table chrpdat.subject_disposition as
    select SITE,
           count(*) as N,
           sum(EVENT = 1) as N_TRANSITION,
           sum(CNSR = 1) as N_CENSORED,
           min(AVAL) as MIN_FOLLOWUP_Y,
           median(AVAL) as MEDIAN_FOLLOWUP_Y,
           max(AVAL) as MAX_FOLLOWUP_Y
    from chrpdat.chrp_adtte
    group by SITE;
quit;

proc export data=chrpdat.chrp_adtte
    outfile="&derived_dir/chrp_adtte.csv"
    dbms=csv
    replace;
run;

proc export data=chrpdat.subject_disposition
    outfile="&result_dir/chrp_subject_disposition.csv"
    dbms=csv
    replace;
run;
