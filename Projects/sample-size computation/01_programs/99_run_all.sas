/* Run all programs for the sample size computation module. */

%macro include_project_program(program_name);
    %local setup_path program_path;

    %let setup_path = /home/&sysuserid/Projects/sample-size computation/01_programs/00_setup.sas;
    %if not %sysfunc(fileexist(&setup_path)) %then
        %let setup_path = /home/&sysuserid/biostat-portfolio-sas/Projects/sample-size computation/01_programs/00_setup.sas;

    %include "&setup_path";

    %let program_path = &program_dir/&program_name;
    %include "&program_path";
%mend;

%include_project_program(01_sample_size_overview.sas);
