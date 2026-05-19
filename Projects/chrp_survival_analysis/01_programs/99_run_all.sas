/* Run the full CHR-P survival analysis module and save a QC log. */

%macro include_project_setup(project_id);
    %local setup_path;
    %let setup_path = /home/&sysuserid/Projects/&project_id/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/&project_id/01_programs/00_setup.sas;
    %include "&setup_path";
%mend;

%include_project_setup(chrp_survival_analysis);

proc printto log="&log_dir/chrp_survival_analysis.log" new;
run;

%include "&program_dir/01_prepare_chrp_adtte.sas";
%include "&program_dir/02_kaplan_meier_and_cox.sas";

proc printto;
run;
