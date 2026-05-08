/* Shared setup for the Biostat Portfolio SAS examples. */

%let repo_root = %sysfunc(pathname(work));

/* Update this path when running locally if WORK is not the repository root. */
%let portfolio_root = /Users/ido/Documents/GitHub/biostat-portfolio-sas;

libname out "&portfolio_root/results";

options nodate nonumber validvarname=v7;

ods graphics on;
