# Academic Stress and Suicide Risk Among South Korean Adolescents

Stata code for my Master of Public Policy thesis at the KDI School of Public Policy and Management (2026).

**Research question:** Does the start of the Korean academic year on March 2 increase suicide risk among students?

**Method:** Difference-in-differences comparing students aged 11–19 with the rest of the population in a window around March 2, with region, occupation, year and month fixed effects, plus an event study of daily effects.

**Finding:** Suicide deaths among students rise significantly after March 2, with no comparable increase in the rest of the population.

## Files

- `MPP_Thesis_PakeezaAbid.pdf`: the full thesis
- `code/thesis_analysis.do`: Stata code for the analysis

## Data

The analysis uses data from Statistics Korea (KOSIS / MDIS). The raw data is not included in this repository. To repeat the analysis, request or download the data from the Statistics Korea portal and save it on your computer.

## How to run

1. Download the data (see above).
2. Open `code/thesis_analysis.do` in Stata.
3. Change the file path at the top of the script to the folder on your computer where you saved the data.
4. Run the whole file.

## Author

Pakeeza Abid, MPP, KDI School of Public Policy and Management
