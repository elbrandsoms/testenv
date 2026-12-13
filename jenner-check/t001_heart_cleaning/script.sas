/* sample rows standing in for CASUSER.HEART1 (same columns as the heart-failure dataset) */
libname casuser ".";
data casuser.heart1;
  length Sex $1 ChestPainType $3 RestingECG $6 ExerciseAngina $1 ST_Slope $4;
  input Age Sex $ ChestPainType $ RestingBP Cholesterol FastingBS RestingECG $ MaxHR ExerciseAngina $ Oldpeak ST_Slope $ HeartDisease;
  datalines;
50 M ASY 160 297 0 LVH 91 N 2.8 Up 0
65 F TA 119 118 0 LVH 139 Y 0.2 Down 0
54 M ASY 160 198 1 ST 163 N 1.5 Up 0
43 F NAP 133 223 1 ST 154 N 2.8 Down 1
72 M ASY 103 143 0 LVH 131 Y 1.9 Flat 1
42 M TA 161 45 1 Normal 142 Y 0.4 Flat 1
42 M ATA 148 300 1 LVH 125 Y 0.4 Up 0
41 M NAP 152 149 1 Normal 178 Y 2.5 Flat 0
59 F TA 166 197 0 LVH 154 N 3.3 Flat 1
51 F ASY 101 212 1 Normal 138 Y 0.5 Flat 1
57 F TA 102 31 0 ST 122 N 2.9 Down 1
46 F NAP 140 189 1 ST 138 Y 0.9 Down 0
54 M ASY 130 167 0 LVH 145 Y 0.9 Flat 1
49 F NAP 110 172 0 LVH 147 N 1.1 Up 0
55 M ASY 143 43 1 LVH 106 N 2.8 Flat 1
57 F ASY 153 290 1 Normal 142 Y 1.0 Flat 1
70 M ATA 158 265 1 LVH 133 Y 0.9 Flat 0
50 M ATA 165 101 1 LVH 96 Y 3.1 Up 1
50 M TA 106 58 1 Normal 122 N 0.5 Up 0
42 M NAP 130 140 0 Normal 152 N 0.4 Up 1
74 F ATA 160 165 0 Normal 106 Y 0.0 Up 1
37 M TA 140 80 1 Normal 134 N 3.9 Flat 1
51 M ASY 154 63 0 LVH 90 N 0.9 Up 0
58 F TA 105 220 0 ST 170 N 2.6 Down 1
64 M NAP 127 274 1 LVH 165 Y 3.3 Flat 0
36 F ASY 133 62 1 LVH 105 N 0.5 Down 0
72 M TA 118 120 1 Normal 157 Y 0.6 Up 0
56 M ATA 114 246 1 LVH 128 Y 0.9 Down 0
41 M ATA 170 166 0 Normal 120 Y 1.7 Down 1
51 F TA 144 284 1 Normal 138 Y 3.2 Flat 1
;
run;

DATA CASUSER.HEART_Clean;
  SET CASUSER.HEART1;

  IF Sex = "Y" THEN Sex = 1; 
    ELSE Sex = 0;

  IF ExerciseAngina = "Y" THEN ExerciseAngina = 1; 
    ELSE ExerciseAngina = 0;

  IF RestingECG = "LVH" THEN RestingECG_dummy = 1;
	ELSE RestingECG_dummy = 0;
  IF RestingECG = "Normal" THEN RestingECG_dummy1 = 1;
	ELSE RestingECG_dummy1 = 0;
  IF RestingECG = "ST" THEN RestingECG_dummy2 = 1;
	ELSE RestingECG_dummy2 = 0;

  IF ST_Slope = "Up" THEN ST_Slope_dummy = 1;
	ELSE ST_Slope_dummy = 0;
  IF ST_Slope = "Down" THEN ST_Slope_dummy1 = 1;
	ELSE ST_Slope_dummy1 = 0;
  IF ST_Slope = "Flat" THEN ST_Slope_dummy2 = 1;
	ELSE ST_Slope_dummy2 = 0;

  IF ChestPainType = "ASY" THEN ChestPainType_Dummy = 1;
	ELSE ChestPainType_Dummy = 0;
  IF ChestPainType = "NAP" THEN ChestPainType_Dummy1 = 1;
	ELSE ChestPainType_Dummy1 = 0;  
  IF ChestPainType = "ATA" THEN ChestPainType_Dummy2 = 1;
	ELSE ChestPainType_Dummy2 = 0;
run;

data casuser.heart1;
set CASUSER.HEART_Clean;
drop RestingECG ST_Slope ChestPainType;
run;

proc means n nmiss;
  var _numeric_;


proc means;
  var _numeric_;


PROC UNIVARIATE PLOT NORMAL;

proc sgplot;
  histogram Age;
  density Age;
run;

proc gradboost data=CASUSER.heart1 outmodel=CASUSER.gradboost_model;
   input Age RestingBP Cholesterol FastingBS MaxHR Oldpeak / level = interval;
   input Sex RestingECG_dummy RestingECG_dummy1 RestingECG_dummy2 ST_Slope_dummy 
	ST_Slope_dummy1 ST_Slope_dummy2 ChestPainType_Dummy ChestPainType_Dummy1 
	ChestPainType_Dummy2  / level = nominal;
   target HeartDisease /level=nominal;
   autotune popsize=5 maxiter=2 objective=ASE;
   output out=CASUSER.score_at_runtime;
   ods output FitStatistics=fit_at_runtime;
run;
