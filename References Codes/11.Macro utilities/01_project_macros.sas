/********************************************************************************
Program: 01_project_macros.sas
Purpose: Small reusable macros for project analyses.
********************************************************************************/

%macro quick_contents(data=);
   proc contents data=&data. varnum;
      title "Contents: &data.";
   run;
%mend;

%macro quick_missing(data=, vars=);
   proc means data=&data. n nmiss;
      var &vars.;
      title "Missing summary: &data.";
   run;
%mend;

%macro freq_by(data=, row=, col=);
   proc freq data=&data.;
      tables &row.*&col. / chisq fisher missing;
      title "Frequency: &row. by &col.";
   run;
%mend;

%macro means_by(data=, class=, vars=);
   proc means data=&data. n nmiss mean std median q1 q3 min max maxdec=2;
      class &class.;
      var &vars.;
      title "Means: &vars. by &class.";
   run;
%mend;

%macro export_csv(data=, file=);
   proc export data=&data.
      outfile="&file."
      dbms=csv
      replace;
   run;
%mend;

/* Example calls:
%quick_contents(data=work.analysis);
%quick_missing(data=work.analysis, vars=age baseline outcome);
%freq_by(data=work.analysis, row=treatment, col=response);
%means_by(data=work.analysis, class=treatment, vars=age baseline outcome);
%export_csv(data=work.analysis, file=&out./analysis.csv);
*/

