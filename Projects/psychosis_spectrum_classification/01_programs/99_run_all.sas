/* Run all programs for the psychosis spectrum classification project. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_spectrum_classification);
%include "&program_dir/01_import_feature_engineering.sas";
%include "&program_dir/02_baseline_signal_screening.sas";
%include "&program_dir/03_binary_logistic_classifier.sas";
%include "&program_dir/04_multiclass_and_discriminant_models.sas";
%include "&program_dir/05_model_reporting_qc.sas";
