/********************************************************************************
Program: 02_genmod_poisson_negative_binomial_gee.sas
Purpose: Count outcomes, rates, binary GLM, and repeated-measures GEE.
********************************************************************************/

%let data = work.analysis;

/* Poisson rate model with offset */
data work.rate_analysis;
   set &data.;
   log_person_time = log(person_time);
run;

proc genmod data=work.rate_analysis;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model event_count = treatment age sex / dist=poisson link=log offset=log_person_time;
   estimate "Rate ratio: Active vs Placebo" treatment 1 -1 / exp;
   title "Poisson regression for event rates";
run;

/* Negative binomial when Poisson is overdispersed */
proc genmod data=work.rate_analysis;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model event_count = treatment age sex / dist=negbin link=log offset=log_person_time;
   estimate "Rate ratio: Active vs Placebo" treatment 1 -1 / exp;
   title "Negative binomial model for overdispersed counts";
run;

/* Binary GLM through GENMOD */
proc genmod data=&data. descending;
   class treatment(ref="Placebo") sex(ref="F") / param=ref;
   model response = treatment baseline age sex / dist=binomial link=logit;
   estimate "Odds ratio: Active vs Placebo" treatment 1 -1 / exp;
   title "Binary GLM using PROC GENMOD";
run;

/* GEE for repeated binary outcomes */
proc genmod data=work.long_binary descending;
   class subject_id treatment(ref="Placebo") visit sex / param=ref;
   model response = treatment visit treatment*visit baseline age sex
      / dist=binomial link=logit;
   repeated subject=subject_id / type=exch corrw;
   title "GEE logistic model for repeated binary outcomes";
run;

