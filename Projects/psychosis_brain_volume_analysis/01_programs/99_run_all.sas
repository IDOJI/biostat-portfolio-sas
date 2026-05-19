/* Run all psychosis brain volume portfolio programs in order. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(psychosis_brain_volume_analysis);
%include "&program_dir/01_import_and_prepare_adam.sas";
%include "&program_dir/02_baseline_sample_size_primary.sas";
%include "&program_dir/03_medication_exposure.sas";
%include "&program_dir/04_longitudinal_survival.sas";
