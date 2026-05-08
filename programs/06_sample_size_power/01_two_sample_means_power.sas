/* Sample size and power for comparing two independent means. */

%include "/Users/ido/Documents/GitHub/biostat-portfolio-sas/programs/00_setup.sas";

ods html path="&portfolio_root/results/06_sample_size_power"
    file="two_sample_means_power.html" style=htmlblue;

title "Two-Sample Mean Difference Power";

proc power;
    twosamplemeans
        test=diff
        meandiff = 4 6 8
        stddev = 10
        power = 0.80 0.90
        alpha = 0.05
        npergroup = .;
run;

ods html close;
title;
