/* Optional appendix: randomized pilot study allocation template. */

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
    file="06_randomization_appendix.html"
    style=htmlblue;

title "Appendix Randomization: Block Schedule Template by Sex and Handedness";

proc plan seed=20260512;
    factors STRATUM=4 ordered BLOCK=30 ordered SLOT=4 random / noprint;
    output out=psydat.rand_schedule
        STRATUM cvals=("Female_Right" "Female_Nonright" "Male_Right" "Male_Nonright")
        SLOT cvals=("Standard medication management"
                    "Dose optimization intervention"
                    "Standard medication management"
                    "Dose optimization intervention");
run;
quit;

proc sort data=psydat.rand_schedule;
    by STRATUM BLOCK;
run;

data schedule_seq;
    set psydat.rand_schedule;
    by STRATUM BLOCK;
    retain RANDSEQ;

    if first.STRATUM then RANDSEQ = 0;
    RANDSEQ + 1;

    ARM = SLOT;
    keep STRATUM RANDSEQ BLOCK ARM;
run;

data patients_for_randomization;
    set psydat.anl_patients;
    length STRATUM $30;
    STRATUM = catx("_", SEX, ifc(NONRIGHT = 1, "Nonright", "Right"));
run;

proc sort data=patients_for_randomization;
    by STRATUM USUBJID;
run;

data patients_for_randomization;
    set patients_for_randomization;
    by STRATUM;
    retain RANDSEQ;

    if first.STRATUM then RANDSEQ = 0;
    RANDSEQ + 1;
run;

proc sort data=schedule_seq;
    by STRATUM RANDSEQ;
run;

data psydat.adrand_appendix;
    merge patients_for_randomization(in=a)
          schedule_seq(in=b);
    by STRATUM RANDSEQ;
    if a;
    length RANDDT 8;
    RANDDT = "12MAY2026"d;
    format RANDDT yymmdd10.;
    label
        ARM = "Randomized pilot intervention arm"
        STRATUM = "Randomization stratum";
run;

title "Randomization Counts by Stratum and Arm";

proc freq data=psydat.adrand_appendix;
    tables STRATUM*ARM / norow nocol nopercent;
run;

proc print data=psydat.adrand_appendix(obs=24) noobs;
    var USUBJID STRATUM RANDSEQ BLOCK ARM RANDDT;
run;

ods html close;
title;

proc export data=psydat.adrand_appendix
    outfile="&result_dir/randomization_appendix.csv"
    dbms=csv replace;
run;

