/********************************************************************************
Program: 01_linear_regression_ancova.sas
Purpose: Linear regression and ANCOVA templates.
********************************************************************************/

%let data = work.analysis;

/* ANCOVA: common clinical endpoint model */
proc glm data=&data. plots=diagnostics;
   class treatment sex site;
   model change = treatment baseline age sex site / solution clparm;
   lsmeans treatment / pdiff cl;
   estimate "Active vs Placebo" treatment 1 -1 / cl;
   title "ANCOVA model for change from baseline";
quit;

/* Continuous predictor regression with diagnostics */
proc reg data=&data. plots(only)=(diagnostics residuals fitplot);
   model outcome = baseline age biomarker / vif clb;
   output out=work.reg_diag
      predicted=pred
      residual=resid
      student=student_resid
      cookd=cookd;
   title "Linear regression diagnostics";
run;
quit;

/* Robust standard errors through PROC SURVEYREG */
proc surveyreg data=&data.;
   class treatment sex;
   model change = treatment baseline age sex / solution;
   title "Linear model with robust covariance";
run;

