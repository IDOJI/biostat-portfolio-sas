/********************************************************************************
Program: 01_import_and_export.sas
Purpose: Import CSV/XLSX/text data and export analysis outputs.
********************************************************************************/

/* CSV import */
proc import datafile="&raw./adsl.csv"
   out=work.adsl_raw
   dbms=csv
   replace;
   guessingrows=max;
run;

/* Excel import */
proc import datafile="&raw./labs.xlsx"
   out=work.labs_raw
   dbms=xlsx
   replace;
   sheet="Sheet1";
   getnames=yes;
run;

/* External fixed/list input template */
filename rawtxt "&raw./events.txt";

data work.events_raw;
   infile rawtxt dlm="|" dsd firstobs=2 truncover;
   length subject_id $20 event_type $40;
   input subject_id $
         event_date :yymmdd10.
         event_type :$40.
         severity;
   format event_date yymmdd10.;
run;

/* DATALINES template for small reproducible examples */
data work.example;
   length subject_id $20 treatment $12 sex $1;
   input subject_id $ treatment $ sex $ age baseline outcome;
   datalines;
S001 Active  F 42 18.2 13.4
S002 Placebo M 55 21.5 20.1
S003 Active  F 37 17.8 12.2
;
run;

/* Export cleaned dataset */
proc export data=work.example
   outfile="&out./example_clean.csv"
   dbms=csv
   replace;
run;

/* Export to XLSX */
proc export data=work.example
   outfile="&out./example_clean.xlsx"
   dbms=xlsx
   replace;
   sheet="clean";
run;

