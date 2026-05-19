/********************************************************************************
Program: 02_model_diagnostics.sas
Purpose: Reusable diagnostics after regression modeling.
********************************************************************************/

%let diag = work.reg_diag;

proc means data=&diag. n mean std min p1 p5 p95 p99 max;
   var resid student_resid cookd;
   title "Regression diagnostic summaries";
run;

proc sgplot data=&diag.;
   scatter x=pred y=resid;
   refline 0 / axis=y;
   xaxis label="Predicted value";
   yaxis label="Residual";
   title "Residual vs predicted";
run;

proc sgplot data=&diag.;
   histogram student_resid;
   density student_resid / type=normal;
   refline -2 2 / axis=x lineattrs=(pattern=shortdash);
   title "Studentized residual distribution";
run;

proc sgplot data=&diag.;
   scatter x=pred y=cookd / datalabel=subject_id;
   yaxis label="Cook's distance";
   title "Influence check";
run;

