/********************************************************************************
Program: 01_mixed_model_repeated_measures.sas
Purpose: Repeated measures and longitudinal outcome templates.
********************************************************************************/

%let data = work.longitudinal;

/* Continuous repeated outcome: MMRM-style model */
proc mixed data=&data. method=reml;
   class subject_id treatment(ref="Placebo") visit sex site;
   model outcome = treatment visit treatment*visit baseline age sex site / solution ddfm=kr;
   repeated visit / subject=subject_id type=un r rcorr;
   lsmeans treatment*visit / diff cl;
   ods output lsmeans=work.mmrm_lsmeans diffs=work.mmrm_diffs;
   title "Mixed model for repeated measures";
run;

/* Random intercept and slope model */
proc mixed data=&data. method=reml;
   class subject_id treatment(ref="Placebo") sex;
   model outcome = treatment time treatment*time baseline age sex / solution ddfm=kr;
   random intercept time / subject=subject_id type=un;
   title "Random intercept and slope model";
run;

/* Binary repeated outcome */
proc glimmix data=&data.;
   class subject_id treatment(ref="Placebo") visit sex;
   model response(event="1") = treatment visit treatment*visit baseline age sex
      / dist=binomial link=logit solution;
   random intercept / subject=subject_id;
   lsmeans treatment*visit / ilink diff oddsratio cl;
   title "Longitudinal binary outcome model";
run;

