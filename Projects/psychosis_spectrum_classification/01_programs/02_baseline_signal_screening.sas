/* Baseline signal screening before fitting classifier models. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);

ods html path="&result_dir"
    file="02_baseline_signal_screening.html"
    style=htmlblue;

title "Training and Validation Counts by Group";

proc freq data=pcsdat.classification_features;
    tables GROUP*ROLE PATIENT*ROLE / missing norow nocol;
run;

title "Baseline Continuous Features by Binary Target";

ods output Summary=pcsdat.screen_continuous_by_patient;
ods exclude all;

proc means data=pcsdat.classification_features n nmiss mean std median q1 q3 min max;
    class PATIENT;
    var AGE TIV BASE_HIPPO_TOT BASE_TBV BASE_VENTRICLE BASE_HIPPO_ASYM;
run;

ods exclude none;

title "Baseline Categorical Features by Binary Target";

ods output CrossTabFreqs=pcsdat.screen_categorical_by_patient;
ods exclude all;

proc freq data=pcsdat.classification_features;
    tables PATIENT*(SEX HAND SITE) / missing chisq;
run;

ods exclude none;

title "Univariate Logistic Screen: Baseline Hippocampal Volume";

ods output
    ParameterEstimates=pcsdat.screen_pe_hippo
    OddsRatios=pcsdat.screen_or_hippo
    Association=pcsdat.screen_auc_hippo;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    model PATIENT_BIN(event='1') = BASE_HIPPO_100 / outroc=pcsdat.screen_roc_hippo;
run;

ods exclude none;

title "Univariate Logistic Screen: Baseline Ventricle Volume";

ods output
    ParameterEstimates=pcsdat.screen_pe_vent
    OddsRatios=pcsdat.screen_or_vent
    Association=pcsdat.screen_auc_vent;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    model PATIENT_BIN(event='1') = BASE_VENT_1000 / outroc=pcsdat.screen_roc_vent;
run;

ods exclude none;

title "Univariate Logistic Screen: Hippocampal Asymmetry";

ods output
    ParameterEstimates=pcsdat.screen_pe_asym
    OddsRatios=pcsdat.screen_or_asym
    Association=pcsdat.screen_auc_asym;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    model PATIENT_BIN(event='1') = BASE_HIPPO_ASYM_100 / outroc=pcsdat.screen_roc_asym;
run;

ods exclude none;

data pcsdat.screen_univariate_auc;
    length FEATURE $32;
    set pcsdat.screen_auc_hippo(in=a)
        pcsdat.screen_auc_vent(in=b)
        pcsdat.screen_auc_asym(in=c);

    if a then FEATURE = "Baseline hippocampus";
    else if b then FEATURE = "Baseline ventricle";
    else if c then FEATURE = "Hippocampal asymmetry";

    if upcase(strip(Label2)) = "C" then AUC = nValue2;
    else if upcase(strip(Label1)) = "C" then AUC = nValue1;

    if not missing(AUC);
    keep FEATURE AUC;
    format AUC 6.3;
run;

title "Concise Univariate Screening AUC";

proc print data=pcsdat.screen_univariate_auc noobs;
run;

proc export data=pcsdat.screen_continuous_by_patient
    outfile="&result_dir/table_02a_screen_continuous_by_patient.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.screen_categorical_by_patient
    outfile="&result_dir/table_02b_screen_categorical_by_patient.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.screen_univariate_auc
    outfile="&result_dir/table_02c_univariate_auc.csv"
    dbms=csv replace;
run;

ods html close;
title;
