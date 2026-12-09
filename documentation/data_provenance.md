# Data Provenance

Data set: **2025 Survey of Consumer Finances (SCF), Summary Extract Public Data**, three files in `data/raw/`:

- `scfp2025excel.zip`: the download as published.
- `SCFP2025.csv`: the data. It is the zip's only file, unzipped unchanged.
- `bulletin.macro.txt`: the data dictionary.

**How to read this file.** Every claim is followed by the publisher's own words, in quotation marks, and a source code from the list below. Claims about what this project did, such as download times, are marked **[P]**; they are project records, not publisher statements. Anything the publisher's pages do not support is marked **UNVERIFIED** and left for the project owner to check. Nothing is filled in from general knowledge. Quotes were checked on 2026-12-09.

**Sources**

| Code | Source |
|---|---|
| [L] | Landing page: https://www.federalreserve.gov/econres/scfindex.htm |
| [A] | About the SCF: https://www.federalreserve.gov/econres/aboutscf.htm |
| [CB] | 2025 codebook: https://www.federalreserve.gov/econres/files/codebk2025.txt |
| [DICT] | Data dictionary: `data/raw/bulletin.macro.txt` (https://www.federalreserve.gov/econres/files/bulletin.macro.txt) |
| [RC] | Recent Changes: https://www.federalreserve.gov/econres/scf_recentchanges.htm |
| [CH] | Changes for 2025 (PDF): https://www.federalreserve.gov/econres/files/2025_scf_changes.pdf |
| [FAQ] | SCF FAQs: https://www.federalreserve.gov/econres/scf_faqs.htm |
| [D] | Board website policies: https://www.federalreserve.gov/disclaimer.htm |
| [P] | Project record: what this project observed or did (not a publisher statement) |

## 1. Source and publisher

| Claim | Support |
|---|---|
| The data set is the 2025 SCF Summary Extract Public Data, holding summary variables used in the Federal Reserve's report. | [L] "Summary Extract Public Data - Summary variables used in the Federal Reserve Report – all dollar variables inflation-adjusted to 2025 dollars." |
| The data were collected by NORC at the University of Chicago. | [CB] "Data for the 2025 SCF were collected by NORC, a social science research center at the University of Chicago." |
| The survey is sponsored by the Federal Reserve Board, with the IRS Statistics of Income Division. | [CB] "The SCF is sponsored by the Board of Governors of the Federal Reserve System in cooperation with the Statistics of Income Division of the Internal Revenue Service." |
| The publisher is the Board of Governors of the Federal Reserve System. | [L] Citation box: "Publisher Board of Governors of the Federal Reserve System" |

## 2. Address and date

| Claim | Support |
|---|---|
| Landing page: https://www.federalreserve.gov/econres/scfindex.htm | [L] Citation box: "URL https://www.federalreserve.gov/econres/scfindex.htm" |
| Data file: https://www.federalreserve.gov/econres/files/scfp2025excel.zip | [L] In the "Summary Extract Public Data" table, row "CSV", the link "CSV extract data (2 MB ZIP)" points to `/econres/files/scfp2025excel.zip`. |
| Data dictionary: https://www.federalreserve.gov/econres/files/bulletin.macro.txt | [L] In the same table, Documentation column, the link "SAS macro - Variable Definitions (TXT)" points to `/econres/files/bulletin.macro.txt`. |
| The address without "www." redirects to the "www." address. | [P] Observed on 2026-12-09: the server answered with a permanent redirect (HTTP 301). |
| Date and time of download | [P] See the Download record at the end of this file, written by `scripts/01_download_data.R`. |

## 3. Version

| Claim | Support |
|---|---|
| This release is the October 2026 final public version of the 2025 SCF. | [CB] "the final public version (October 2026 version) of the 2025 SCF data set" |
| The Federal Reserve's summary report is dated October 9, 2026. | [L] "Changes in U.S. Family Finances from 2022 to 2025: Evidence from the Survey of Consumer Finances PDF October 9, 2026" |
| The CSV extract was last updated 11/18/2026. | [L] Row "CSV", "CSV extract data (2 MB ZIP)", Last Updated "11/18/2026" |
| The data dictionary was last updated on **conflicting dates**: 10/9/2026 or 11/18/2026. | [L] The row holding "SAS macro - Variable Definitions (TXT)" shows Last Updated "10/9/2026". However, [RC] under "November 18, 2026" lists "Summary Extract Files, SAS Macro File" with the note quoted in the next row. [P] The server reported the file as last modified 18 Nov 2026. **UNVERIFIED** which date is correct; the owner should decide how to record it. |
| A correction was made on November 18, 2026. | [RC] Under the date "November 18, 2026", the heading "Summary Extract Files, SAS Macro File" and the note "NHNFIN was being adjusted for inflation twice in the Summary Extract SAS macro program, and this has been corrected." |
| NHNFIN is non-financial assets minus the value of the primary residence. | [DICT] "NHNFIN=NFIN-HOUSES;" and, above the HOUSES calculation, the comment "value of primary residence;" |

## 4. License and citation

| Claim | Support |
|---|---|
| The data are public domain and may be copied and shared without permission, citing the Board. | [D] "Unless otherwise indicated, information on Board's website is in the public domain and may be copied and distributed without permission. Please cite to the Board as the source of the information." |
| The publisher's citation fields | [L] Citation box: "URL https://www.federalreserve.gov/econres/scfindex.htm"; "DOI Identifier https://doi.org/10.17016/8799.1"; "Creator Board of Governors of the Federal Reserve Board"; "Name 2025 Survey of Consumer Finances"; "Publisher Board of Governors of the Federal Reserve System"; "Publication Year 2026" |
| The survey team is credited as the Division of Research and Statistics, Microeconomic Surveys. | [L] The page's machine-readable data: "creditText":"Division of Research and Statistics, Microeconomic Surveys" |
| The publisher gives no further citation guidance. | [P] No citation guidance was found on the [FAQ] page or elsewhere on [L] beyond the Citation box. |

**Suggested citation.** Every element below is copied from the [L] Citation box:

> Board of Governors of the Federal Reserve Board (2026). *2025 Survey of Consumer Finances*. Board of Governors of the Federal Reserve System. https://doi.org/10.17016/8799.1

**UNVERIFIED:** the publisher lists the fields but does not give a formatted citation. The order used here (Creator (Year). Name. Publisher. DOI) is the project's arrangement, not the publisher's. The creator name ("…Federal Reserve Board") is kept exactly as listed, although the publisher's own name is "…Federal Reserve System".

## 5. How obtained

| Claim | Support |
|---|---|
| Scripted download, with no click-through or sign-in, so there are no manual steps. | [P] On 2026-12-09 both addresses returned the files directly. The first download was by Claude Code with `curl`; the CSV was unzipped from the zip with `unzip`. |
| The download can be reproduced by a script. | [P] `scripts/01_download_data.R` fetches a file only if it is missing, checks it against the recorded checksum, and never overwrites a raw file. |

## 6. File facts

| Claim | Support |
|---|---|
| File names, sizes, SHA-256 checksums, rows and columns | [P] Download record below, written by `scripts/01_download_data.R`. |
| The public file should have 21,800 rows for 4,360 families. | [L] "there are 21,800 records in the public data set for 4,360 families." On every run, the script compares its own count with this figure and writes the result in the Download record. |
| The publisher states no column count, so the column count cannot be matched. | [P] No number of columns or variables for the Summary Extract was found on [L] or in [DICT] (checked 2026-12-09). The column count in the Download record is as counted by `scripts/01_download_data.R`. |

## 7. What it covers

| Claim | Support |
|---|---|
| One row is one of five imputed versions ("implicates") of one family. | [L] "Missing data in the survey have been imputed five times using a multiple imputation technique. The information is stored in five separate imputation replicates (implicates)." |
| `YY1` is a random family ID; `Y1` is the family ID times 10 plus the implicate number. | [CB] "each case included in the public version of the data set has been given a random identification number (YY1)." and "The record ID numbers (X1 and Y1) correspond to the case ID number times 10, plus the number of the implicate" |
| A "family" is the primary economic unit. | [CB] "the PEU consists of an economically dominant single individual or couple (married or living as partners) in a household and all other individuals in the household who are financially interdependent with that individual or couple." |
| Place and population: U.S. families | [L] "The Survey of Consumer Finances (SCF) is normally a triennial cross-sectional survey of U.S. families." |
| The weights represent 128.6 million households per implicate. | [CB] "the population defined by the weights for *each implicate* (see above) is 128.6 million households" |
| The extract's weight `WGT` is the full weight divided by 5. | [DICT] A comment split over two lines, "divide weight by 5 so totals estimated on the 5 implicates" / "jointly are correct;", followed by "WGT=X42001/5;" |
| Period: survey year 2025 | [L] "The 2025 Survey of Consumer Finances (SCF) is the most recent survey conducted." |
| Interview dates (when in 2025 the fieldwork happened) | **UNVERIFIED.** No sentence giving the interview dates was found. |
| Income refers to calendar year 2024. | [DICT] The extract's `INCOME` is built from question X5729: "INCOME=MAX(0,X5729);". [CB] Question X5729 reads: "How much was the total income you (and your family living here) received in 2024 from all sources, before taxes and other deductions were made?" |
| 2024 income is adjusted to survey-year dollars. | [DICT] "ADJINC: set=YES (default) to adjust lagged income to survey year dollars" |
| All dollar amounts are in 2025 dollars. | [L] "all dollar variables inflation-adjusted to 2025 dollars." |
| Interviews were computer-assisted. | [CB] "The 2025 SCF data were collected using computer-assisted personal interviewing (CAPI)." |
| 69% of interviews were by telephone. | [CB] "For the 2025 survey, the data indicate that 69 percent of all the interviews were completed by telephone." |
| 7% of interviews were in Spanish. | [CB] "Of the 4367 interviews, 7 percent were conducted in Spanish." |
| Participation was voluntary. | [A] "Participation in the study is strictly voluntary." |
| Dual-frame sample, part one: an area-probability sample of 3,188 interviews | [CB] "The SCF is based on a dual-frame sample design. One set of the survey cases was selected from a standard multi-stage area-probability design. This part of the sample, which contributed 3,188 cases to the final set of interviews…" |
| Dual-frame sample, part two: an IRS-based list sample of 1,179 interviews favoring wealthy families | [CB] "The other set of the survey cases was selected as a list sample from statistical records (the Individual Research Tax File) derived from tax data by the Statistics of Income Division of the Internal Revenue Service (SOI)." "This second sample was designed to disproportionately select families that were likely to be relatively wealthy" "The list sample contributed 1,179 cases to the final set of interviews." |
| 4,367 families were interviewed. | [L] "for the 4,367 families interviewed for the survey, there are 21,835 records in the data set." |

## 8. Known limits

| Claim | Support |
|---|---|
| The Forbes 400 are excluded by design. | [CB] "By design, the SCF sample excludes people who are included in the Forbes Magazine list of the 400 wealthiest people in the U.S." |
| Seven families were removed from the public data for privacy, because their net worth reached the Forbes-list level. | [L] "Seven observations were deleted for the public version of the data set for purposes of disclosure avoidance; thus, there are 21,800 records in the public data set for 4,360 families." [CB] "there were  observations that had net worth at least equal to the minimum level needed to qualify for the Forbes list. … it was decided to remove them from the public version of the data set. Thus, the public version of the data set contains 4,360 of the 4,367 observations in the full data set." (The codebook leaves the number blank.) |
| Wealthy households respond less often; the list sample and weights partly correct for this. | [CB] "Evidence suggests that there is differentially higher nonresponse among wealthy households." "By using frame data for the list sample, the SCF has the means to identify and make some corrections for such nonresponse." The weights "are intended to compensate for unequal probabilities of selection in the original design and for unit nonresponse (failure to obtain an interview)." |
| Values were altered for privacy, with no key showing which. | [CB] "For some discrete variables, small or unusual cells were collapsed … Continuous variables were rounded. Data were also blurred by other means intentionally not specified." "For each of these cases, a selection of critical variables was set to missing and statistically imputed" "there is no key in this codebook or in the data set that would allow users to identify with certainty either which data items have been smoothed or otherwise altered" |
| Analyses must allow for the five implicates and the sample design. | [L] "Failure to account for the imputations and the complex sample design will result in incorrect estimation of standard errors." [CB] "Some regression packages will treat each of the five implicates as an independent observation and correspondingly inflate the reported statistical significance of results." |
| Weights are essential, because the sample is not equal-probability. | [CB] "Because the SCF sample is not an equal-probability design, weights play a critical role in interpreting the survey data." |
| Many variables are highly skewed; means are sensitive to outliers, while medians compare better. | [CB] "many of the variables collected in the SCF are highly skewed in their distributions … estimates of characteristics of such variables may be distorted by outliers." "medians of financial characteristics estimated from the SCF should compare well with medians estimated from other surveys … However, estimates of means will often differ" |
| Public-data results may differ from the Federal Reserve's published report. | [CB] "Results users may obtain from using this release of the 2025 SCF data may differ from those reported in this article for several reasons." (Reasons given: trimmed weights, privacy alterations and corrected errors.) |
| Data describe the family, not individuals. | [CB] "it is not possible, in general, to make direct separate estimates of the financial characteristics of the individuals in the survey households unless one is prepared to make a number of fairly complex assumptions." |
| Income is for 2024 (see section 7); assets and debts are measured as of the 2025 interview. | **UNVERIFIED** for the assets-and-debts part. No sentence was found stating the date to which assets and debts refer. |
| The 2025 questionnaire changed from 2022. | [CB] "The 2025 questionnaire had several changes from the 2022 version. A new hypothetical financial emergency option was added, where respondents could indicate that they would work more or get another job in times of financial stress. More education loan mop-up questions were added" "The previous set of questions asking about the impacts of the pandemic were removed and replaced with a new set of variables asking about the household's financial challenges in general." "The education loan section was reworked." |
| Items listed in "Changes for 2025" | [CH] The document's section headings: "Economic Experiences"; "Home Insurance"; "Current Education Loan Questions"; "Past Student Loans"; "Spending"; "Dependency"; "Telework"; "Other Household Members Social Security and SSI Payments"; "Unexpected Payment"; "Type of Assistance Income"; "Financial Support Received"; "Expected Age"; "Health Insurance Payer (Only NPEU variable, X7799, added)". The caregiving and health questions are untitled items listed after "Economic Experiences". |
| These items are new in 2025 and cannot be compared with earlier years. | **UNVERIFIED.** The document lists the questions but does not say in words that each one is new or has no earlier equivalent. |
| An extract variable has been recoded across years before. | [RC] "Changed recoding on summary variable EDUC. Those with professional and doctorate degrees are coded as "14" (the maximal unit) in the 1989-2013 data but were being coded as "15" in the 2016." |

## Items left for the owner (UNVERIFIED)

1. Which "last updated" date to record for the data dictionary: 10/9/2026 (landing page) or 11/18/2026 (Recent Changes and the server).
2. The interview dates for the 2025 survey.
3. The date to which assets and debts refer.
4. Whether the items in "Changes for 2025" are new questions with no earlier equivalent.
5. The order of fields in the suggested citation; the publisher gives the fields, not a format.

<!-- >>> download record (written by scripts/01_download_data.R) >>> -->
## Download record

*Written automatically by `scripts/01_download_data.R`; do not edit by hand.*
*Last run: 2026-12-09 13:57:40 PST.*

| File (in data/raw/) | Address | Obtained (date and time) | Size (bytes) | SHA-256 checksum |
|---|---|---|---|---|
| `scfp2025excel.zip` | https://www.federalreserve.gov/econres/files/scfp2025excel.zip | 2026-12-09 13:42:27 PST (file timestamp) | 2,148,297 | `183d1ecb39c83bd3c5bd7d69ee28ae2f96a23c2d8311650126c3c3bdbc126fb8` |
| `SCFP2025.csv` | unzipped from `scfp2025excel.zip` | 2026-12-09 13:42:31 PST (file timestamp) | 21,202,688 | `8f6de8f528de484eeca6eb01a19566a0f084ba21452c1198e8eebf03fc43a8f8` |
| `bulletin.macro.txt` | https://www.federalreserve.gov/econres/files/bulletin.macro.txt | 2026-12-09 13:42:27 PST (file timestamp) | 168,270 | `c94aa215f1293d84c3c99452dcc587659df1145fa37791fe42fb5931404173e0` |

**Data file `SCFP2025.csv`:** 21,800 rows and 362 columns. Each family appears in five rows (five imputations), so the rows represent 4,360 families.

| Count | This file | Publisher's statement | Result |
|---|---|---|---|
| Rows | 21,800 | 21,800 (landing page: "there are 21,800 records in the public data set for 4,360 families.") | Matches |
| Columns | 362 | None stated | Cannot be compared; recorded as counted by this script (see File facts above) |

To check the raw files are untouched, run `shasum -a 256 data/raw/*` and compare with the table above.
<!-- <<< download record <<< -->
