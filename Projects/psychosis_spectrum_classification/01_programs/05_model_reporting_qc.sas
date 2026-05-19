/* Final reporting, ROC overlays, feature dictionary, and QC exports. */

/*------------------------------------------------------------*
 | 0. Project setup
 *------------------------------------------------------------*/

%macro include_project_setup(project_id);
    %local setup_path;

    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;

    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;

    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);


/*------------------------------------------------------------*
 | 1. Open reporting destination
 *------------------------------------------------------------*/

ods html path="&result_dir"
    file="05_model_reporting_qc.html"
    style=htmlblue;


/*------------------------------------------------------------*
 | 2. Feature dictionary
 *------------------------------------------------------------*/

title "Feature Dictionary";

data pcsdat.feature_dictionary;
    length FEATURE $32 FEATURE_SET $24 DESCRIPTION $120;
    infile datalines dlm="|" truncover;
    input FEATURE $ FEATURE_SET $ DESCRIPTION $;
    datalines;
AGE|Clinical|Age at baseline
SEX|Clinical|Sex as categorical predictor
HAND|Clinical|Handedness as categorical predictor
SITE|Acquisition|MRI acquisition site
TIV|Acquisition|Total intracranial volume adjustment covariate
BASE_HIPPO_100|Baseline MRI|Baseline total hippocampal volume per 100 units
BASE_TBV_10|Baseline MRI|Baseline total brain volume per 10 units
BASE_VENT_1000|Baseline MRI|Baseline lateral ventricle volume per 1000 units
BASE_HIPPO_ASYM_100|Baseline MRI|Baseline left-right hippocampal asymmetry per 100 units
;
run;

proc print data=pcsdat.feature_dictionary noobs;
run;


/*------------------------------------------------------------*
 | 3. Binary model validation AUC and metrics
 *------------------------------------------------------------*/

title "Binary Model Validation AUC";

proc print data=pcsdat.binary_model_auc noobs;
    format AUC 6.3;
run;

title "Binary Model Validation Metrics";

proc print data=pcsdat.binary_confusion noobs;
run;


/*------------------------------------------------------------*
 | 4. Combine validation ROC source data
 *------------------------------------------------------------*/

data pcsdat.binary_valid_roc_all;
    length MODEL $40;

    set pcsdat.binary_clinical_valid_roc(in=a)
        pcsdat.binary_baseline_valid_roc(in=b)
        pcsdat.binary_stepwise_valid_roc(in=c);

    if a then MODEL = "Clinical";
    else if b then MODEL = "Baseline MRI";
    else if c then MODEL = "Stepwise baseline";
run;


/*------------------------------------------------------------*
 | 5. Add AUC values to ROC legend labels
 *------------------------------------------------------------*/

proc sql;
    create table pcsdat.binary_valid_roc_plot as
    select r.*,
           case
               when missing(a.AUC) then
                   cats(r.MODEL, " (AUC=NA)")
               else
                   cats(r.MODEL, " (AUC=", strip(put(a.AUC, 6.3)), ")")
           end as MODEL_AUC length=64
    from pcsdat.binary_valid_roc_all as r
    left join pcsdat.binary_model_auc as a
        on r.MODEL = a.MODEL
    where not missing(r._1MSPEC_)
      and not missing(r._SENSIT_);
quit;


/*------------------------------------------------------------*
 | 6. Important ROC plotting fix:
 |    SERIES/STEP connects points in row order.
 |    Therefore ROC coordinates must be sorted before plotting.
 *------------------------------------------------------------*/

proc sort data=pcsdat.binary_valid_roc_plot;
    by MODEL_AUC _1MSPEC_ _SENSIT_;
run;


/*------------------------------------------------------------*
 | 7. Plot validation ROC curves
 *------------------------------------------------------------*/

title "Figure 1. Validation ROC Curves for Binary Psychosis Classification";

ods graphics / imagename="figure_01_binary_validation_roc"
    imagefmt=png
    width=7in
    height=5in;

proc sgplot data=pcsdat.binary_valid_roc_plot;
    step x=_1MSPEC_ y=_SENSIT_ /
        group=MODEL_AUC
        lineattrs=(thickness=2);

    lineparm x=0 y=0 slope=1 /
        transparency=0.55
        lineattrs=(pattern=shortdash);

    xaxis label="1 - Specificity"
        values=(0 to 1 by 0.1)
        min=0
        max=1;

    yaxis label="Sensitivity"
        values=(0 to 1 by 0.1)
        min=0
        max=1;

    keylegend / location=inside position=bottomright across=1;
run;


/*------------------------------------------------------------*
 | 8. QC: Missingness in classifier feature sets
 *------------------------------------------------------------*/

title "QC: Missingness in Classifier Feature Sets";

proc sql;
    create table pcsdat.qc_feature_completeness as
    select GROUP,
           ROLE,
           count(*) as N_SUBJECTS,
           sum(COMPLETE_BASELINE) as N_COMPLETE_BASELINE,
           calculated N_COMPLETE_BASELINE / calculated N_SUBJECTS
               as PCT_COMPLETE_BASELINE format=percent8.1
    from pcsdat.classification_features
    group by GROUP, ROLE
    order by GROUP, ROLE;

    create table pcsdat.model_inventory as
    select "Binary clinical logistic" as MODEL length=48,
           "PATIENT" as TARGET length=24,
           "Clinical/acquisition covariates" as FEATURE_SCOPE length=80
    union all
    select "Binary baseline MRI logistic",
           "PATIENT",
           "Clinical/acquisition plus baseline MRI"
    union all
    select "Binary stepwise logistic",
           "PATIENT",
           "Stepwise selection from baseline candidate features"
    union all
    select "Generalized logit multiclass",
           "GROUP",
           "Three-class HC/FEP/Chronic classification"
    union all
    select "Linear discriminant benchmark",
           "GROUP",
           "Baseline continuous MRI feature benchmark";
quit;

proc print data=pcsdat.qc_feature_completeness noobs;
run;

proc print data=pcsdat.model_inventory noobs;
run;


/*------------------------------------------------------------*
 | 9. Export reporting outputs
 *------------------------------------------------------------*/

proc export data=pcsdat.feature_dictionary
    outfile="&result_dir/table_05a_feature_dictionary.csv"
    dbms=csv
    replace;
run;

proc export data=pcsdat.binary_valid_roc_plot
    outfile="&result_dir/figure_01_binary_validation_roc_source.csv"
    dbms=csv
    replace;
run;

proc export data=pcsdat.qc_feature_completeness
    outfile="&result_dir/qc_05_feature_completeness.csv"
    dbms=csv
    replace;
run;

proc export data=pcsdat.model_inventory
    outfile="&result_dir/table_05b_model_inventory.csv"
    dbms=csv
    replace;
run;


/*------------------------------------------------------------*
 | 10. Close reporting destination
 *------------------------------------------------------------*/

ods html close;
title;