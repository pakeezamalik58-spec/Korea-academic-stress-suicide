* =========================================================================
* Project:  Academic Stress and Suicide Risk Among South Korean Adolescents
* Author:   Pakeeza Abid
* Program:  Master of Public Policy thesis, KDI School of Public Policy
*           and Management (2026). Supervisor: Professor David Sungho Park
* File:     Replication code for all tables and figures in the thesis
* =========================================================================
*
* Data
*   Mortality microdata, 1997-2023, from the Microdata Integrated Service
*   (MDIS), Statistics Korea. The data cannot be shared and is not included
*   in this repository.
*     merged_data_translatedvnames.dta   all deaths (raw merged file)
*     suicide_only_data.dta              suicide deaths only (created in Part 1)
*
* Outputs, in thesis order
*   Table 1   Summary statistics                         Part 2
*   Figure 1  Annual suicide deaths, 1997-2023           Part 3
*   Figure 2  Average suicide deaths by month            Part 3
*   Table 2   Suicide deaths by occupation code          Part 4
*   Figure 3  Daily deaths within each month: control    Part 5
*   Figure 4  Daily deaths within each month: students   Part 5
*   Figure 5  Daily pattern across the year: all         Part 6
*   Figure 6  Daily pattern across the year: students    Part 6
*   Table 3   Difference-in-differences results          Part 7
*   Figure 7  Event study around March 2                 Part 8
*   Figure 8  Day-of-week pattern among students         Part 9
*
* Definitions used throughout
*   Treatment group: occupation code 13 (students and unemployed), age 11-19
*   Control group:   all other individuals
*   Post period:     on or after March 2 (start of the academic year)
*   Window:          February 20 to March 12 (about 10 days either side)
*
* Comment tags
*   [CHANGED]  code changed from the original do-files, with the reason
*   [ADDED]    line added so the file runs from top to bottom
*   [REBUILT]  no matching code was found in the original files; this
*              code was written to reproduce the thesis figure. Check
*              the output against the thesis before relying on it.
*   [CHECK]    original code kept as it was, but worth checking
*
* Graph files are named figure1_..., figure2_... to match the thesis
* numbering ([CHANGED] from the original export names).
*
* Each Part loads its own data, so Parts can be run separately once
* Part 1 has created suicide_only_data.dta.
* =========================================================================


* -------------------------------------------------------------------------
* PART 0. Setup
* -------------------------------------------------------------------------

clear all
set more off

* [ADDED] Set this to the folder that holds the data. All file paths
* below are relative to it (the original files mixed relative and
* absolute paths).
global root "/path/to/Thesis_Alldatafiles"
cd "$root"

* Packages (install once)
ssc install reghdfe
ssc install ftools
ssc install estout
ssc install regsave
ssc install asdoc
ssc install blindschemes   // [ADDED] provides scheme(plotplain), used in Figure 8


* -------------------------------------------------------------------------
* PART 1. Data preparation: suicide-only dataset
* Source: Thesis_Suicidetrends_17_09.do
* -------------------------------------------------------------------------

use "merged_data_translatedvnames.dta", clear

* Check the two cause-of-death classifications
tab cause1_code if cause104_code == 102
tab cause1_code if cause57_code == 55

* Binary suicide indicator from cause104_code and cause57_code
* [CHECK] This uses OR (|). The regressions in Parts 7 and 8 define
* suicide with AND (&). Confirm which definition you intend; the two
* can give different samples.
gen suicide = 0
replace suicide = 1 if cause104_code == 102 | cause57_code == 55
label variable suicide "Death by suicide (constructed from cause104_code and cause57_code)"
tab suicide

* Keep suicide deaths only
keep if suicide == 1

* [CHANGED] Removed a second save to an absolute path on your computer.
save "suicide_only_data.dta", replace


* -------------------------------------------------------------------------
* PART 2. Table 1: Summary statistics
* Source: Regressions.do
* -------------------------------------------------------------------------

use "suicide_only_data.dta", clear   // [ADDED]

gen female = sex == 2

* [CHECK] marital_status == 1 is labelled "Single" in your other
* do-files (1 = Single, 2 = Married). If that coding is right, this
* variable measures single, not married, and the "Married" row in
* Table 1 (mean 0.284) would need correcting.
gen married = marital_status == 1

gen student_unemployed = occupation_code == 13

* Age coded 999 is missing
replace age = . if age == 999

* [ADDED] Labels so the table rows read as in the thesis
label variable age                "Age"
label variable female             "Female"
label variable married            "Married"
label variable student_unemployed "Student and Unemployed"
label variable report_year        "Year"

* [CHECK] The thesis row "Year" may come from year rather than
* report_year (your files used both). Compare the mean with Table 1.
estpost tabstat age female married student_unemployed report_year, ///
    statistics(count mean sd) columns(statistics)

esttab using "table1_summary.tex", ///
    cells("count(fmt(0)) mean(fmt(3)) sd(fmt(3))") ///
    label nonumber noobs unstack replace


* -------------------------------------------------------------------------
* PART 3. Figures 1 and 2: Annual and monthly suicide deaths
* -------------------------------------------------------------------------

*****************************************************
* Figure 1. Annual suicide deaths, 1997-2023
* Source: Regressions.do
*****************************************************

use "suicide_only_data.dta", clear   // [ADDED]

collapse (count) suicide, by(year)

twoway ///
(line suicide year, lcolor(gray) lwidth(medthick)), ///
xtitle("Year", size(small)) ///
ytitle("Number of Suicide Deaths", size(small)) ///
xlabel(1997(2)2023, labsize(small) nogrid) ///
ylabel(, labsize(small) angle(horizontal) nogrid) ///
scheme(s2color) ///
graphregion(color(white)) ///
plotregion(color(white))

graph export "figure1_annual_trend.pdf", replace


*****************************************************
* Figure 2. Average suicide deaths by calendar month
* Source: Week1.do
*****************************************************

* [CHANGED] Path made relative. Your file used an absolute path to
* "merged_data_translatedvnames copy.dta".
* [CHECK] This figure defines suicide as cause57_code == 55 only,
* unlike Part 1. Kept as in the original so the figure matches.
use "merged_data_translatedvnames copy.dta", clear

keep if cause57_code == 55
gen suicide = cause57_code == 55

tostring death_date, replace

drop year
gen year  = substr(death_date, 1, 4)
gen month = substr(death_date, 5, 2)
gen day   = substr(death_date, -2, 2)

foreach v of var year month day {
    destring `v', replace
}

* [CHANGED] Order of steps. In the file the data was first collapsed
* by month, which removes year, so the year-month average could not
* run afterwards. Here: total deaths in each year-month, then the
* average of those totals for each month, as described in the
* thesis note to Figure 2.
collapse (sum) suicide, by(year month)
collapse (mean) suicide, by(month)

label define monthlbl 1 "Jan" 2 "Feb" 3 "Mar" 4 "Apr" 5 "May" 6 "Jun" ///
    7 "Jul" 8 "Aug" 9 "Sep" 10 "Oct" 11 "Nov" 12 "Dec", replace
label values month monthlbl

twoway (connected suicide month, ///
lcolor(gs6) mcolor(gs6) msymbol(o)), ///
xlabel(1(1)12, valuelabel) ///
xtitle("Month") ///
ytitle("Number of Suicide Deaths") ///
legend(off) ///
xlabel(, nogrid) ///
ylabel(, nogrid)

graph export "figure2_monthly_average.pdf", replace   // [ADDED]


* -------------------------------------------------------------------------
* PART 4. Table 2: Suicide deaths by occupation code
* Source: Regressions.do
* -------------------------------------------------------------------------

use "suicide_only_data.dta", clear   // [ADDED]

tab occupation_code
asdoc tab occupation_code, replace


* -------------------------------------------------------------------------
* PART 5. Figures 3 and 4: Daily suicide deaths within each month
* -------------------------------------------------------------------------

* [REBUILT] Your files contain this 12-panel graph for the whole
* population (Week1.do) but not the two versions in the thesis:
* control group in blue (Figure 3) and students aged 11-19 in red
* (Figure 4). This block reuses your loop and adds the group split.

use "suicide_only_data.dta", clear
drop report_*

gen str8 death_str = string(death_date, "%08.0f")
gen death_year  = real(substr(death_str,1,4))
gen death_month = real(substr(death_str,5,2))
gen death_day   = real(substr(death_str,7,2))
drop death_str

keep if death_year >= 1997 & death_year <= 2023

* Same treatment definition as the regressions
gen treat = (occupation_code == 13 & age >= 11 & age <= 19)

local monthnames "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec"

foreach g in 0 1 {
    preserve
    keep if treat == `g'

    collapse (sum) suicide, by(death_month death_day)

    drop if death_day > 28 & death_month == 2
    drop if death_day > 30 & inlist(death_month,4,6,9,11)
    sort death_month death_day

    local col  = cond(`g' == 1, "red", "blue")
    local yopt = cond(`g' == 1, "ylabel(0(10)50)", "")
    local graphs ""

    forvalues m = 1/12 {
        local mname : word `m' of `monthnames'
        twoway ///
            (line suicide death_day if death_month==`m', lcolor(`col')) ///
            (scatter suicide death_day if death_month==`m', msymbol(circle) msize(vsmall) mcolor(`col')), ///
            title("`mname'") xtitle("Day of Month") ytitle("Number of Suicides") ///
            `yopt' name(g`g'_m`m', replace) nodraw ///
            scheme(s2color) graphregion(color(white)) plotregion(color(white))
        local graphs "`graphs' g`g'_m`m'"
    }

    graph combine `graphs', cols(4) imargin(2 2 2 2) graphregion(color(white))
    if `g' == 0 graph export "figure3_daily_by_month_control.png", width(2400) replace
    if `g' == 1 graph export "figure4_daily_by_month_students.png", width(2400) replace

    restore
}


* -------------------------------------------------------------------------
* PART 6. Figures 5 and 6: Daily suicide pattern across the year
* Source: Week1.do
* -------------------------------------------------------------------------

*****************************************************
* Figure 5. All individuals
*****************************************************

use "suicide_only_data.dta", clear
drop report_*

gen str8 death_str = string(death_date, "%08.0f")
gen death_year  = real(substr(death_str,1,4))
gen death_month = real(substr(death_str,5,2))
gen death_day   = real(substr(death_str,7,2))
drop death_str

keep if death_year >= 1997 & death_year <= 2023

* Total deaths on each calendar day, all years combined
collapse (sum) suicide, by(death_month death_day)

drop if death_day > 28 & death_month == 2
drop if death_day > 30 & inlist(death_month,4,6,9,11)

* Continuous day of year
gen doy = mdy(death_month, death_day, 2000) - mdy(1,1,2000) + 1
sort doy

twoway (line suicide doy, lcolor(black) lwidth(medthick)) ///
       , xline(1 32 60 91 121 152 182 213 244 274 305 335, lpattern(dash) lcolor(gs12)) ///
         xtitle("Months") ///
         ytitle("Number of Suicides") ///
         title("Daily Suicide Pattern (1997–2023)") ///
         xlabel(1 "Jan" 32 "Feb" 60 "Mar" 91 "Apr" 121 "May" 152 "Jun" ///
                182 "Jul" 213 "Aug" 244 "Sep" 274 "Oct" 305 "Nov" 335 "Dec") ///
         scheme(s1color) graphregion(color(white)) plotregion(color(white))

graph export "figure5_daily_pattern_all.png", replace width(2400)   // [ADDED]


*****************************************************
* Figure 6. Students
*****************************************************

use "suicide_only_data.dta", clear
drop report_*

gen str8 death_str = string(death_date, "%08.0f")
gen death_year  = real(substr(death_str,1,4))
gen death_month = real(substr(death_str,5,2))
gen death_day   = real(substr(death_str,7,2))
drop death_str

keep if death_year >= 1997 & death_year <= 2023

* [CHECK] The thesis describes this figure as students aged 11-19, but
* the code keeps everyone aged 19 or under in occupation 13. Kept as in
* the original so the figure matches. For 11-19 use:
*   keep if age >= 11 & age <= 19 & occupation_code == 13
keep if age <= 19 & occupation_code == 13

collapse (sum) suicide, by(death_month death_day)

drop if death_day > 28 & death_month == 2
drop if death_day > 30 & inlist(death_month,4,6,9,11)

gen doy = mdy(death_month, death_day, 2000) - mdy(1,1,2000) + 1
sort doy

twoway (line suicide doy, lcolor(black) lwidth(medthick)) ///
       , xline(1 32 60 91 121 152 182 213 244 274 305 335, lpattern(dash) lcolor(gs12)) ///
         xtitle("Months") ///
         ytitle("Number of Suicides") ///
         title("Daily Suicide Pattern- Students (1997–2023)") ///
         xlabel(1 "Jan" 32 "Feb" 60 "Mar" 91 "Apr" 121 "May" 152 "Jun" ///
                182 "Jul" 213 "Aug" 244 "Sep" 274 "Oct" 305 "Nov" 335 "Dec") ///
         scheme(s1color) graphregion(color(white)) plotregion(color(white))

* [CHANGED] File name. The original name was also used by another graph.
graph export "figure6_daily_pattern_students.png", replace width(2400)


* -------------------------------------------------------------------------
* PART 7. Table 3: Difference-in-differences regressions
* Source: Regressions.do ("Revision Regressions")
* -------------------------------------------------------------------------
*
* Unit of observation: one death. Outcome: 1 if the death is a suicide.
* Sample: all deaths between February 20 and March 12, 1997-2023.

use "merged_data_translatedvnames.dta", clear   // [ADDED]

* Suicide indicator (see the note in Part 1 on AND vs OR)
gen suicide = 0
replace suicide = 1 if cause104_code == 102 & cause57_code == 55
tab suicide

* Stata date from YYYYMMDD
tostring death_date, gen(date_str)
gen date = date(date_str,"YMD")
format date %td

drop year
gen year  = year(date)
gen month = month(date)
gen day   = day(date)

* Window: February 20 to March 12
gen window = 0
replace window = 1 if month == 2 & day >= 20
replace window = 1 if month == 3 & day <= 12
keep if window == 1

* Treatment: students (occupation 13) aged 11-19
gen treat = 0
replace treat = 1 if occupation_code == 13 & age >= 11 & age <= 19

* Post: on or after March 2
gen post = 0
replace post = 1 if month == 3 & day >= 2

gen treatXpost = treat*post

* Fixed effects added step by step; standard errors clustered by
* region and age
eststo clear

eststo m1: reghdfe suicide treatXpost, ///
a(addr_region_code year) vce(cluster addr_region_code age)

eststo m2: reghdfe suicide treatXpost, ///
a(addr_region_code occupation_code year) vce(cluster addr_region_code age)

eststo m3: reghdfe suicide treatXpost, ///
a(addr_region_code occupation_code year month) vce(cluster addr_region_code age)

eststo m4: reghdfe suicide treatXpost, ///
a(addr_region_code occupation_code year#month) vce(cluster addr_region_code age)

* [CHECK] Model 4 uses year-by-month fixed effects (year#month), but
* Table 3 lists it as Month FE, the same as Model 3. Consider labelling
* it "Year × Month FE".
estadd local region_fe "Yes": m1
estadd local occupation_fe "No": m1
estadd local year_fe "Yes": m1
estadd local month_fe "No": m1

estadd local region_fe "Yes": m2
estadd local occupation_fe "Yes": m2
estadd local year_fe "Yes": m2
estadd local month_fe "No": m2

estadd local region_fe "Yes": m3
estadd local occupation_fe "Yes": m3
estadd local year_fe "Yes": m3
estadd local month_fe "Yes": m3

estadd local region_fe "Yes": m4
estadd local occupation_fe "Yes": m4
estadd local year_fe "Yes": m4
estadd local month_fe "Yes": m4

esttab m1 m2 m3 m4 using "table3_did_results.tex", ///
replace se label ///
star(* 0.10 ** 0.05 *** 0.01) ///
mtitles("Model 1" "Model 2" "Model 3" "Model 4") ///
stats(region_fe occupation_fe year_fe month_fe N, ///
labels("Region FE" "Occupation FE" "Year FE" "Month FE" "Observations")) ///
compress


* -------------------------------------------------------------------------
* PART 8. Figure 7: Event study around March 2
* Source: Regressions.do ("Event Study")
* -------------------------------------------------------------------------

use "merged_data_translatedvnames.dta", clear   // [ADDED]

gen suicide = 0
replace suicide = 1 if cause104_code == 102 & cause57_code == 55

tostring death_date, gen(date_str)
gen date = date(date_str,"YMD")
format date %td

drop year
gen year  = year(date)
gen month = month(date)
gen day   = day(date)

gen window = 0
replace window = 1 if month == 2 & day >= 20
replace window = 1 if month == 3 & day <= 12
keep if window == 1

gen treat = 0
replace treat = 1 if occupation_code == 13 & age >= 11 & age <= 19

* Event date: March 2 of each year
gen event_date = mdy(3,2,year)

* Days relative to March 2, within +/-10 days
gen event_time = date - event_date
keep if event_time >= -10 & event_time <= 10

* Shift to non-negative values for factor variables (9 = day -1)
gen event_time_shift = event_time + 10

* Reference period: the day before March 2
reghdfe suicide i.treat##ib9.event_time_shift, ///
a(addr_region_code occupation_code year#month) ///
vce(cluster addr_region_code age)

* Save coefficients and 95% confidence intervals
regsave using "event_results", ci level(95) replace

use "event_results", clear

drop if strpos(var,"0b.treat")
drop if var=="_cons"

* Recover the relative day from the coefficient name
gen time = real(regexs(1)) if regexm(var,"#([0-9]+)\.")
replace time = time - 10
sort time

* Drop the reference day (coefficient fixed at zero)
drop if time == -1

twoway ///
(rcap ci_lower ci_upper time, lc(black)) ///
(scatter coef time, mc(black) msize(small)), ///
yline(0, lpattern(dash)) ///
xline(0, lpattern(dash) lcolor(gs8)) ///
xtitle("Days Relative to Start of Academic Year (March 2)") ///
ytitle("Effect on Suicide Incidence") ///
xlabel(-10 -8 -6 -4 -2 0 2 4 6 8 10) ///
legend(off) ///
graphregion(color(white))

graph export "figure7_event_study.pdf", replace   // [ADDED]


* -------------------------------------------------------------------------
* PART 9. Figure 8: Day-of-week pattern among students
* Source: Week1.do
* -------------------------------------------------------------------------

use "suicide_only_data.dta", clear

gen str8 death_str = string(death_date, "%08.0f")
gen death_year  = real(substr(death_str, 1, 4))
gen death_month = real(substr(death_str, 5, 2))
gen death_day   = real(substr(death_str, 7, 2))

gen death_date1 = mdy(death_month, death_day, death_year)
format death_date1 %td

* Day of week (1 = Monday, ..., 7 = Sunday)
gen death_dow = mod(dow(death_date1) + 6, 7) + 1
label define dow_lbl 1 "Monday" 2 "Tuesday" 3 "Wednesday" 4 "Thursday" 5 "Friday" 6 "Saturday" 7 "Sunday"
label values death_dow dow_lbl

* Students aged 11-19
keep if occupation_code == 13
keep if age>=11 & age<=19
keep if death_year >= 1997 & death_year <= 2023

collapse (sum) suicide, by(death_dow occupation_code)

line suicide death_dow if occupation_code==13, ///
xlabel(1 "Mon" 2 "Tue" 3 "Wed" 4 "Thu" 5 "Fri" 6 "Sat" 7 "Sun", labsize(vsmall) nogrid) ///
ylabel(, labsize(vsmall) angle(horizontal) nogrid) ///
xtitle("Day of Week", size(vsmall)) ///
ytitle("Number of Suicide Deaths", size(vsmall)) ///
scheme(plotplain) ///
graphregion(color(white)) ///
plotregion(color(white))

graph export "figure8_weekly_students.pdf", replace width(2000)

* =========================================================================
* End of file
* =========================================================================
