/* Binary psychosis-spectrum classifiers with validation ROC and confusion tables. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);

ods html path="&result_dir"
    file="03_binary_logistic_classifier.html"
    style=htmlblue;

data pcsdat.binary_confusion;
    length MODEL $40;
    call missing(MODEL, TP, TN, FP, FN, SENSITIVITY, SPECIFICITY, ACCURACY, PPV, NPV);
    stop;
run;

data pcsdat.binary_model_auc;
    length MODEL $40;
    call missing(MODEL, AUC);
    stop;
run;

%macro add_auc(in=, model=);
    proc sort data=&in out=work._roc_sorted;
        by _1MSPEC_;
    run;

    data work._auc;
        length MODEL $40;
        set work._roc_sorted end=last;
        by _1MSPEC_;
        retain PREV_X PREV_Y AUC 0;
        MODEL = "&model";
        X = _1MSPEC_;
        Y = _SENSIT_;

        if _n_ > 1 then AUC + (X - PREV_X) * (Y + PREV_Y) / 2;
        PREV_X = X;
        PREV_Y = Y;

        if last then output;
        keep MODEL AUC;
    run;

    proc append base=pcsdat.binary_model_auc data=work._auc force;
    run;
%mend add_auc;

%macro add_confusion(data=, model=);
    data work._score;
        length MODEL $40;
        set &data;
        MODEL = "&model";
        PROB_PATIENT = P_1;
        PRED_PATIENT = (PROB_PATIENT >= 0.50);
        TP = (PATIENT_BIN = 1 and PRED_PATIENT = 1);
        TN = (PATIENT_BIN = 0 and PRED_PATIENT = 0);
        FP = (PATIENT_BIN = 0 and PRED_PATIENT = 1);
        FN = (PATIENT_BIN = 1 and PRED_PATIENT = 0);
        format PRED_PATIENT predyn.;
    run;

    proc means data=work._score noprint;
        var TP TN FP FN;
        output out=work._cm sum=TP TN FP FN;
    run;

    data work._cm;
        length MODEL $40;
        set work._cm;
        MODEL = "&model";
        SENSITIVITY = TP / (TP + FN);
        SPECIFICITY = TN / (TN + FP);
        ACCURACY = (TP + TN) / (TP + TN + FP + FN);
        PPV = TP / (TP + FP);
        NPV = TN / (TN + FN);
        keep MODEL TP TN FP FN SENSITIVITY SPECIFICITY ACCURACY PPV NPV;
        format SENSITIVITY SPECIFICITY ACCURACY PPV NPV percent8.1;
    run;

    proc append base=pcsdat.binary_confusion data=work._cm force;
    run;
%mend add_confusion;

title "Binary Classifier A: Clinical and Acquisition Covariates";

ods output
    ParameterEstimates=pcsdat.binary_clinical_pe
    Association=pcsdat.binary_clinical_assoc
    FitStatistics=pcsdat.binary_clinical_fit;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    class SEX(ref="Female") HAND(ref="Right") SITE(ref="Site A") / param=ref;
    model PATIENT_BIN(event='1') = AGE SEX HAND SITE TIV
        / outroc=pcsdat.binary_clinical_train_roc lackfit;
    score data=pcsdat.classification_features(where=(ROLE = "VALIDATE" and COMPLETE_BASELINE = 1))
        out=pcsdat.score_binary_clinical
        fitstat
        outroc=pcsdat.binary_clinical_valid_roc;
run;

ods exclude none;

%add_auc(in=pcsdat.binary_clinical_valid_roc, model=Clinical);
%add_confusion(data=pcsdat.score_binary_clinical, model=Clinical);

title "Binary Classifier B: Baseline MRI-Enriched Model";

ods output
    ParameterEstimates=pcsdat.binary_baseline_pe
    Association=pcsdat.binary_baseline_assoc
    FitStatistics=pcsdat.binary_baseline_fit;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    class SEX(ref="Female") HAND(ref="Right") SITE(ref="Site A") / param=ref;
    model PATIENT_BIN(event='1') =
        AGE SEX HAND SITE TIV
        BASE_HIPPO_100 BASE_TBV_10 BASE_VENT_1000 BASE_HIPPO_ASYM_100
        / outroc=pcsdat.binary_baseline_train_roc lackfit;
    score data=pcsdat.classification_features(where=(ROLE = "VALIDATE" and COMPLETE_BASELINE = 1))
        out=pcsdat.score_binary_baseline
        fitstat
        outroc=pcsdat.binary_baseline_valid_roc;
run;

ods exclude none;

%add_auc(in=pcsdat.binary_baseline_valid_roc, model=Baseline MRI);
%add_confusion(data=pcsdat.score_binary_baseline, model=Baseline MRI);

title "Binary Classifier C: Stepwise Baseline MRI Feature Selection";

ods output
    ParameterEstimates=pcsdat.binary_stepwise_pe
    Association=pcsdat.binary_stepwise_assoc
    FitStatistics=pcsdat.binary_stepwise_fit;
ods exclude all;

proc logistic data=pcsdat.classification_features;
    where ROLE = "TRAIN" and COMPLETE_BASELINE = 1;
    class SEX(ref="Female") HAND(ref="Right") SITE(ref="Site A") / param=ref;
    model PATIENT_BIN(event='1') =
        AGE SEX HAND SITE TIV
        BASE_HIPPO_100 BASE_TBV_10 BASE_VENT_1000 BASE_HIPPO_ASYM_100
        / selection=stepwise slentry=0.20 slstay=0.20 details
          outroc=pcsdat.binary_stepwise_train_roc;
    score data=pcsdat.classification_features(where=(ROLE = "VALIDATE" and COMPLETE_BASELINE = 1))
        out=pcsdat.score_binary_stepwise
        fitstat
        outroc=pcsdat.binary_stepwise_valid_roc;
run;

ods exclude none;

%add_auc(in=pcsdat.binary_stepwise_valid_roc, model=Stepwise baseline);
%add_confusion(data=pcsdat.score_binary_stepwise, model=Stepwise baseline);

title "Validation AUC Summary";

proc print data=pcsdat.binary_model_auc noobs;
    format AUC 6.3;
run;

title "Validation Confusion Matrix Metrics at Threshold 0.50";

proc print data=pcsdat.binary_confusion noobs;
run;

proc export data=pcsdat.binary_model_auc
    outfile="&result_dir/table_03a_binary_validation_auc.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.binary_confusion
    outfile="&result_dir/table_03b_binary_validation_confusion.csv"
    dbms=csv replace;
run;

proc export data=pcsdat.binary_stepwise_pe
    outfile="&result_dir/table_03c_stepwise_parameter_estimates.csv"
    dbms=csv replace;
run;

ods html close;
title;
