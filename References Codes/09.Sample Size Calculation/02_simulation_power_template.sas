/********************************************************************************
Program: 02_simulation_power_template.sas
Purpose: Simulation-based power template when PROC POWER is not enough.
********************************************************************************/

%macro sim_power_binary(npergroup=100, p0=0.30, p1=0.45, nsim=1000, alpha=0.05);
   data work.sim_results;
      call streaminit(20260512);
      do sim = 1 to &nsim.;
         do treatment = 0 to 1;
            do subject = 1 to &npergroup.;
               p = ifn(treatment=0, &p0., &p1.);
               response = rand("Bernoulli", p);
               output;
            end;
         end;
      end;
   run;

   ods exclude all;
   ods output ChiSq=work.chisq_results;
   proc freq data=work.sim_results;
      by sim;
      tables treatment*response / chisq;
   run;
   ods exclude none;

   data work.power_est;
      set work.chisq_results;
      where Statistic = "Chi-Square";
      reject = (Prob < &alpha.);
   run;

   proc means data=work.power_est mean;
      var reject;
      title "Estimated power from simulation";
   run;
%mend;

%sim_power_binary(npergroup=100, p0=0.30, p1=0.45, nsim=1000);

