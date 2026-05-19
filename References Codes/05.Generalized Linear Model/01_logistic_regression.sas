/********************************************************************************
Program: 01_logistic_regression.sas
Purpose: Binary outcome logistic regression and ROC templates.
********************************************************************************/

%let data = work.analysis;

proc logistic data=&data. plots(only)=(roc effect);
   class treatment(ref="Placebo") sex(ref="F") site / param=ref;
   model response(event="1") = treatment baseline age sex site / clodds=wald;
   oddsratio treatment;
   oddsratio age / units=10;
   roc "Adjusted model" treatment baseline age sex site;
   output out=work.logit_pred pred=phat lower=lcl upper=ucl;
   title "Adjusted logistic regression";
run;

/* Classification cut point review */
data work.logit_class;
   set work.logit_pred;
   pred_response = (phat >= 0.50);
run;

proc freq data=work.logit_class;
   tables response*pred_response / nocol norow nopercent;
   title "Confusion table at 0.50 threshold";
run;

