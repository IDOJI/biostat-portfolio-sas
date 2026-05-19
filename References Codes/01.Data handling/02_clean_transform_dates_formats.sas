/********************************************************************************
Program: 02_clean_transform_dates_formats.sas
Purpose: Clean raw variables, handle dates, derive variables, apply formats.
********************************************************************************/

proc format;
   value trtfmt
      0 = "Placebo"
      1 = "Active";
   value $sexfmt
      "F" = "Female"
      "M" = "Male";
   value missflag
      0 = "Observed"
      1 = "Missing";
run;

data work.analysis;
   set work.adsl_raw;

   length treatment_label $20 sex_clean $1 age_group $12;
   label treatment_label = "Treatment group"
         baseline        = "Baseline value"
         outcome         = "Endpoint value"
         change          = "Change from baseline";

   /* Convert common raw encodings */
   subject_id = strip(subject_id);
   sex_clean  = upcase(strip(sex));

   /* Example date conversion from character to SAS date */
   if not missing(enroll_date_char) then enroll_date = input(enroll_date_char, yymmdd10.);
   format enroll_date yymmdd10.;

   /* Convert special missing strings before numeric conversion */
   if upcase(strip(outcome_char)) in ("NA", "N/A", ".", "") then outcome = .;
   else outcome = input(outcome_char, best12.);

   change = outcome - baseline;

   if age < 40 then age_group = "<40";
   else if 40 <= age < 65 then age_group = "40-64";
   else if age >= 65 then age_group = "65+";

   missing_outcome = missing(outcome);

   format treatment trtfmt. sex_clean $sexfmt. missing_outcome missflag.;
run;

/* Quick checks */
proc contents data=work.analysis varnum;
run;

proc freq data=work.analysis;
   tables treatment sex_clean age_group missing_outcome / missing;
run;

proc means data=work.analysis n nmiss mean std min p25 median p75 max;
   var age baseline outcome change;
run;

