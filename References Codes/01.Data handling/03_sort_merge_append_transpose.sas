/********************************************************************************
Program: 03_sort_merge_append_transpose.sas
Purpose: Common data restructuring patterns.
********************************************************************************/

/* Sort before DATA step merge */
proc sort data=work.adsl out=work.adsl_s nodupkey;
   by subject_id;
run;

proc sort data=work.labs out=work.labs_s;
   by subject_id visit;
run;

/* One-to-many merge */
data work.labs_analysis;
   merge work.labs_s(in=in_labs)
         work.adsl_s(in=in_adsl keep=subject_id treatment age sex);
   by subject_id;
   if in_labs and in_adsl;
run;

/* Duplicate review */
proc sort data=work.labs out=work.labs_dups nouniquekey;
   by subject_id visit test_code;
run;

/* Append same-structure datasets */
proc append base=work.all_visits data=work.visit1 force;
run;

proc append base=work.all_visits data=work.visit2 force;
run;

/* SQL joins are often clearer for multi-table joins */
proc sql;
   create table work.analysis_sql as
   select a.subject_id,
          a.treatment,
          a.age,
          b.visit,
          b.test_code,
          b.result
   from work.adsl as a
   inner join work.labs as b
      on a.subject_id = b.subject_id;
quit;

/* Wide to long */
proc transpose data=work.wide_measurements
   out=work.long_measurements(rename=(_name_=visit col1=value));
   by subject_id treatment;
   var week0 week4 week8 week12;
run;

/* Long to wide */
proc sort data=work.long_measurements;
   by subject_id treatment visit;
run;

proc transpose data=work.long_measurements
   out=work.wide_again(drop=_name_)
   prefix=value_;
   by subject_id treatment;
   id visit;
   var value;
run;

