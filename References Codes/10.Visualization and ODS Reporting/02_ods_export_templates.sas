/********************************************************************************
Program: 02_ods_export_templates.sas
Purpose: ODS Excel/PDF output and ODS OUTPUT capture.
********************************************************************************/

/* Capture procedure tables into SAS datasets */
ods output ParameterEstimates=work.model_params
           FitStatistics=work.fit_stats;
proc logistic data=work.analysis descending;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model response = treatment baseline age sex;
run;
ods output close;

/* Excel workbook with multiple sheets */
ods excel file="&out./analysis_report.xlsx"
   options(embedded_titles="yes" frozen_headers="yes");

ods excel options(sheet_name="Descriptive");
proc means data=work.analysis n mean std median q1 q3 min max maxdec=2;
   class treatment;
   var age baseline outcome change;
   title "Descriptive statistics";
run;

ods excel options(sheet_name="Model");
proc print data=work.model_params label;
   title "Model parameter estimates";
run;

ods excel close;

/* PDF shell */
ods pdf file="&out./analysis_report.pdf" style=journal;
proc freq data=work.analysis;
   tables treatment*response / chisq;
   title "Treatment by response";
run;
ods pdf close;

