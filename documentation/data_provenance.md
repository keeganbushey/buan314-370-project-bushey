# Data Provenance

Data set: **2025 Survey of Consumer Finances (SCF), Summary Extract Public Data**, three files in `data/raw/`:

- `scfp2025excel.zip`: the download as published.
- `SCFP2025.csv`: the data. It is the zip's only file, unzipped unchanged.
- `bulletin.macro.txt`: the data dictionary.

**How to read this file.** Every claim is followed by the publisher's own words, in quotation marks, and a source code from the list below. Claims about what this project did, such as download times, are marked **[P]**; they are project records, not publisher statements. Where the publisher's pages are silent, the record says so and makes no claim; nothing is filled in from general knowledge. Quotes were checked on 2026-12-09.

**Sources**

| Code | Source |
|---|---|
| [L] | Landing page: https://www.federalreserve.gov/econres/scfindex.htm |
| [A] | About the SCF: https://www.federalreserve.gov/econres/aboutscf.htm |
| [CB] | 2025 codebook: https://www.federalreserve.gov/econres/files/codebk2025.txt |
| [CB22] | 2022 codebook: https://www.federalreserve.gov/econres/files/codebk2022.txt |
| [OUT] | 2025 Questionnaire Outline (PDF): https://www.federalreserve.gov/econres/files/scfoutline.2025.pdf |
| [ART] | The article the Citation box's DOI leads to: https://www.federalreserve.gov/publications/changes-in-us-family-finances-from-2022-to-2025.htm |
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
| The landing page dates the data dictionary 10/9/2026, but the dictionary was revised on 11/18/2026; this project's copy is the revised one. | [L] The row holding "SAS macro - Variable Definitions (TXT)" shows Last Updated "10/9/2026". [RC] Under "November 18, 2026" the heading "Summary Extract Files, SAS Macro File" (the SAS macro file is the data dictionary). [P] The server reported the file as last modified 18 Nov 2026, and the project downloaded it on 2026-12-09, after the revision. The landing page's date appears not to have been updated; the project records the dictionary version as **11/18/2026**. |
| A correction was made on November 18, 2026. | [RC] Under the date "November 18, 2026", the heading "Summary Extract Files, SAS Macro File" and the note "NHNFIN was being adjusted for inflation twice in the Summary Extract SAS macro program, and this has been corrected." |
| NHNFIN is non-financial assets minus the value of the primary residence. | [DICT] The comment "total nonfinancial assets excluding principal residences;" followed by "NHNFIN=NFIN-HOUSES;" |

## 4. License and citation

| Claim | Support |
|---|---|
| The data are public domain and may be copied and shared without permission, citing the Board. | [D] "Unless otherwise indicated, information on Board's website is in the public domain and may be copied and distributed without permission. Please cite to the Board as the source of the information." |
| The publisher's citation fields | [L] Citation box: "URL https://www.federalreserve.gov/econres/scfindex.htm"; "DOI Identifier https://doi.org/10.17016/8799.1"; "Creator Board of Governors of the Federal Reserve Board"; "Name 2025 Survey of Consumer Finances"; "Publisher Board of Governors of the Federal Reserve System"; "Publication Year 2026" |
| The DOI in the Citation box belongs to the Federal Reserve's report article, not to the data files. | [P] On 2026-12-09, https://doi.org/10.17016/8799.1 led to [ART], the Federal Reserve Bulletin article "Changes in U.S. Family Finances from 2022 to 2025" (October 2026). The DOI's registration record (Crossref) lists it as a journal article. No separate DOI for the data set was found. |
| The survey team is credited as the Division of Research and Statistics, Microeconomic Surveys. | [L] The page's machine-readable data: "creditText":"Division of Research and Statistics, Microeconomic Surveys" |
| The publisher gives no further citation guidance. | [P] No citation guidance was found on the [FAQ] page or elsewhere on [L] beyond the Citation box. |

**Suggested citation.** The publisher gives the fields, not a formatted citation, so this project arranges them in APA style [P]. Every element is copied from the [L] Citation box. The data set is cited by its URL, because the DOI belongs to the article (see above):

> Board of Governors of the Federal Reserve Board (2026). *2025 Survey of Consumer Finances* [Data set]. Board of Governors of the Federal Reserve System. https://www.federalreserve.gov/econres/scfindex.htm

The creator name ("…Federal Reserve Board") is kept exactly as listed, although the publisher's own name is "…Federal Reserve System". When the report's findings are quoted, cite the article separately by its DOI, https://doi.org/10.17016/8799.1 [ART].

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
| Interview dates are not stated by the publisher, so this project claims only the survey year (2025, row above). | [P] No interview dates were found on [L] or [A], in [CB] or [OUT] (searched 2026-12-09). The record makes no claim about when in the year interviews took place. |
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
| Income is for 2024 (see section 7), while assets and debts are current values at the time of the interview, so the two refer to different dates. | [CB] The asset and debt questions ask about the present: "How much is in this account?" (X3506); "about what would it bring if it were sold today?" (X604); "How much is still owed on this loan?" (X1005). [OUT] Lists "Current value for owners" and "Amount still owed", against "last calendar year" for income. |
| The 2025 questionnaire changed from 2022. | [CB] "The 2025 questionnaire had several changes from the 2022 version. A new hypothetical financial emergency option was added, where respondents could indicate that they would work more or get another job in times of financial stress. More education loan mop-up questions were added" "The previous set of questions asking about the impacts of the pandemic were removed and replaced with a new set of variables asking about the household's financial challenges in general." "The education loan section was reworked." |
| Items listed in "Changes for 2025" | [CH] The document's section headings: "Economic Experiences"; "Home Insurance"; "Current Education Loan Questions"; "Past Student Loans"; "Spending"; "Dependency"; "Telework"; "Other Household Members Social Security and SSI Payments"; "Unexpected Payment"; "Type of Assistance Income"; "Financial Support Received"; "Expected Age"; "Health Insurance Payer (Only NPEU variable, X7799, added)". The caregiving and health questions are untitled items listed after "Economic Experiences". |
| The question numbers listed in "Changes for 2025" did not exist in 2022, so these items have no 2022 values under the same number. | [P] On 2026-12-09, all 91 question numbers that [CH] lists as new were searched for in [CB22]: X25001–X25018, X728, X9320–X9358, X9360–X9378, X7790, X7791, X7792, X7793, X7797, X7798, X7799, X6498, X4142, X4742, X7972, X7979, X7390 and X7391. None appears anywhere in [CB22]; all 91 appear in [CB]. (X6351–X6356, shown in [CH] beside X7799, are left out because [CH] says "Only NPEU variable, X7799, added".) As a control, questions asked in both years (X3506, X513, X805, X5729, X42001) were found in [CB22]. Whether an older question asked something similar under another number is not stated by the publisher. |
| An extract variable has been recoded across years before. | [RC] "Changed recoding on summary variable EDUC. Those with professional and doctorate degrees are coded as "14" (the maximal unit) in the 1989-2013 data but were being coded as "15" in the 2016." |

## Open items

None. Every field is supported by a publisher quote or by a project record [P]. Where the publisher is silent (interview dates, a column count), the record says so instead of making a claim.

<!-- >>> download record (written by scripts/01_download_data.R) >>> -->
## Download record

*Written automatically by `scripts/01_download_data.R`; do not edit by hand.*
*Last run: 2026-12-09 14:01:53 PST.*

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
