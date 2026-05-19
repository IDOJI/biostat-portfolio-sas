/* Baseline multiclass classification and discriminant benchmark models. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);

ods html path="&result_dir"
    file="04_multiclass_and_discriminant_models.html"
    style=htmlblue;

title "Three-Class Generalized Logit Model";
title2 "Target: HC versus FEP versus Chronic psychosis";

ods output
    ParameterEstimates=pcsdat.multiclass_glogit_pe
    FitStatistics=pcsdat.multiclass_glogit_fit;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    class SEX(ref="Female") HAND(ref="Right") SITE(ref="Site A") / param=ref;
    model GROUP_CLASS(ref="HC") =
        AGE SEX HAND SITE TIV
        BASE_HIPPO_100 BASE_TBV_10 BASE_VENT_1000 BASE_HIPPO_ASYM_100
        / link=glogit;
    score data=pcsdat.classification_features(where=(ROLE = "VALIDATE" and COMPLETE_BASELINE = 1))
        out=pcsdat.score_multiclass_glogit
        fitstat;
run;

ods exclude none;

title "Validation Confusion Table: Generalized Logit";

ods output CrossTabFreqs=pcsdat.multiclass_glogit_confusion;
ods exclude all;

proc freq data=pcsdat.score_multiclass_glogit;
    tables GROUP_CLASS*I_GROUP_CLASS / missing norow nocol nopercent;
run;

ods exclude none;

title "Linear Discriminant Benchmark";
title2 "Baseline continuous MRI features only; categorical covariates are excluded";

data work.discrim_ready;
    set pcsdat.classification_features;
    if nmiss(AGE, TIV, BASE_HIPPO_100, BASE_TBV_10, BASE_VENT_1000,
        BASE_HIPPO_ASYM_100) = 0;
run;

ods exclude all;

proc discrim data=work.discrim_ready(where=(ROLE = "TRAIN"))
        testdata=work.discrim_ready(where=(ROLE = "VALIDATE"))
        method=normal pool=yes crossvalidate
        outcross=pcsdat.score_discrim_crossval
        testout=pcsdat.score_discrim_validate;
    class GROUP_CLASS;
    var AGE TIV BASE_HIPPO_100 BASE_TBV_10 BASE_VENT_1000
        BASE_HIPPO_ASYM_100;
    priors proportional;
run;

ods exclude none;

title "Validation Confusion Table: Linear Discriminant Benchmark";

ods output CrossTabFreqs=pcsdat.discrim_validate_confusion;
ods exclude all;

proc freq data=pcsdat.score_discrim_validate;
    tables GROUP_CLASS*_INTO_ / missing norow nocol nopercent;
run;

ods exclude none;

proc sql;
    create table pcsdat.multiclass_glogit_error as
    select count(*) as N_VALIDATION,
           sum(GROUP_CLASS ne I_GROUP_CLASS) as N_MISCLASSIFIED,
           calculated N_MISCLASSIFIED / calculated N_VALIDATION as ERROR_RATE format=percent8.1,
           1 - calculated ERROR_RATE as ACCURACY format=percent8.1
    from pcsdat.score_multiclass_glogit;

    create table pcsdat.discrim_test_error as
    select count(*) as N_VALIDATION,
           sum(GROUP_CLASS ne _INTO_) as N_MISCLASSIFIED,
           calculated N_MISCLASSIFIED / calculated N_VALIDATION as ERROR_RATE format=percent8.1,
           1 - calculated ERROR_RATE as ACCURACY format=percent8.1
    from pcsdat.score_discrim_validate;

    create table pcsdat.multiclass_validation_summary as
    select "Generalized logit" as MODEL length=32, *
    from pcsdat.multiclass_glogit_error
    union all
    select "Linear discriminant", *
    from pcsdat.discrim_test_error;
quit;

title "Validation Accuracy Summary: Multiclass Models";

proc print data=pcsdat.multiclass_validation_summary noobs;
run;

proc export data=pcsdat.multiclass_glogit_confusion
    outfile="&result_dir/table_04a_multiclass_glogit_confusion.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.discrim_validate_confusion
    outfile="&result_dir/table_04b_discriminant_validation_confusion.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.multiclass_validation_summary
    outfile="&result_dir/table_04c_multiclass_validation_summary.csv"
    dbms=csv replace;
run;

ods html close;
title;
