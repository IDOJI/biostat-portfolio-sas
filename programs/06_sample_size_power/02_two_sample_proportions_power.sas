/* Sample size for comparing two independent proportions. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

ods html path="&portfolio_root/results/06_sample_size_power"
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
