/* Sample size for comparing two independent proportions. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

ods html path="&reference_results"
    file="two_sample_proportions_power.html" style=htmlblue;

title "Two-Sample Proportion Difference Power";

proc power;
    twosamplefreq
        test=pchi
        groupproportions = (0.35 0.55) (0.70 0.85) (0.20 0.10)
        power = 0.80 0.90
        alpha = 0.05
        npergroup = .;
run;

ods html close;
title;
