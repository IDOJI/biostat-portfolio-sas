/* Import, clean, merge, and derive analysis-ready clinical trial data. */

%macro include_portfolio_common_setup();
    %local common_setup;
    %let common_setup = /home/&sysuserid/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %if not %sysfunc(fileexist(&common_setup)) %then
        %let common_setup = /home/&sysuserid/biostat-portfolio-sas/References Codes/00.Project setup/01_portfolio_common_setup.sas;
    %include "&common_setup";
%mend;

%include_portfolio_common_setup();

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/adsl.csv"
    out=adsl dbms=csv replace;
    guessingrows=max;
run;

proc import datafile="&portfolio_root/data/synthetic_clinical_trial/efficacy.csv"
    out=efficacy dbms=csv replace;
    guessingrows=max;
run;

proc sort data=adsl;
    by subject_id;
run;

proc sort data=efficacy;
    by subject_id;
run;

data analysis;
    merge efficacy(in=in_eff) adsl(in=in_adsl);
    by subject_id;
    if in_eff and in_adsl;

    sbp_change = sbp - baseline_sbp;
    hba1c_change = hba1c - baseline_hba1c;
    high_baseline_sbp = baseline_sbp >= 140;
    length age_group $8;
    if age < 55 then age_group = "<55";
    else if age < 65 then age_group = "55-64";
    else age_group = "65+";
run;

proc contents data=analysis;
run;

proc means data=analysis n mean std min max;
    class arm week;
    var sbp sbp_change hba1c hba1c_change;
run;

proc export data=analysis
    outfile="&reference_results/analysis_ready.csv"
    dbms=csv replace;
run;
