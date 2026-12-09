# Data Provenance

Data set: **2025 Survey of Consumer Finances (SCF), Summary Extract Public Data**, three files in `data/raw/`:

- `scfp2025excel.zip`: the download as published.
- `SCFP2025.csv`: the data. It is the zip's only file, unzipped unchanged.
- `bulletin.macro.txt`: the data dictionary.

Sources for every statement below:

- the landing page, https://www.federalreserve.gov/econres/scfindex.htm;
- the 2025 codebook, https://www.federalreserve.gov/econres/files/codebk2025.txt;
- the Recent Changes page, https://www.federalreserve.gov/econres/scf_recentchanges.htm;
- the SCF FAQs page, https://www.federalreserve.gov/econres/scf_faqs.htm;
- the "Changes for 2025" document, https://www.federalreserve.gov/econres/files/2025_scf_changes.pdf;
- the Board's website policy, https://www.federalreserve.gov/disclaimer.htm.

| Field | What was recorded |
|---|---|
| **Source and publisher** | **Data set:** 2025 Survey of Consumer Finances, Summary Extract Public Data, which holds the summary variables used in the Federal Reserve's report. **Collected by:** NORC at the University of Chicago, for the Board of Governors of the Federal Reserve System, in cooperation with the Statistics of Income Division of the Internal Revenue Service. **Published by:** the Board of Governors of the Federal Reserve System. |
| **Address and date** | **Landing page:** https://www.federalreserve.gov/econres/scfindex.htm. **Data file:** https://www.federalreserve.gov/econres/files/scfp2025excel.zip, the link "CSV extract data (2 MB ZIP)" in the "Summary Extract Public Data" box. **Data dictionary:** https://www.federalreserve.gov/econres/files/bulletin.macro.txt, the link "SAS macro - Variable Definitions (TXT)" in the same box. The address without "www." redirects here. **Date and time downloaded:** see the Download record below, which is written by `scripts/01_download_data.R`. |
| **Version** | **Data set:** the codebook calls this release the "final public version (October 2026 version)" of the 2025 SCF. **Report:** the summary results were published October 9, 2026. **The two files used here:** both the CSV extract and the data dictionary show "Last Updated 11/18/2026" on the landing page. Among the changes listed under November 18, 2026, the Recent Changes page says the variable NHNFIN (non-financial assets other than the primary home) "was being adjusted for inflation twice in the Summary Extract SAS macro program, and this has been corrected." |
| **License and citation** | **Terms of use, quoted:** "Unless otherwise indicated, information on Board's website is in the public domain and may be copied and distributed without permission. Please cite to the Board as the source of the information." **Citation the publisher gives:** the landing page's "Citation" box lists: Creator: Board of Governors of the Federal Reserve Board. Name: 2025 Survey of Consumer Finances. Publisher: Board of Governors of the Federal Reserve System. Publication year: 2026. URL: https://www.federalreserve.gov/econres/scfindex.htm. DOI identifier: https://doi.org/10.17016/8799.1. The SCF FAQs page gives no other citation guidance. The page's machine-readable data also credits the "Division of Research and Statistics, Microeconomic Surveys". **Suggested citation, in the publisher's form** (its fields, in the order Creator (Year). Name. Publisher. DOI):<br>Board of Governors of the Federal Reserve Board (2026). *2025 Survey of Consumer Finances*. Board of Governors of the Federal Reserve System. https://doi.org/10.17016/8799.1<br>The creator's name is kept exactly as the publisher lists it ("...Federal Reserve Board"), although the publisher's own name is "...Federal Reserve System". |
| **How obtained** | **Method:** scripted download, with no click-through or sign-in, so there are no manual steps. **First download:** 2026-12-09, by Claude Code with `curl` from the two addresses above. The CSV was then unzipped from the zip with `unzip`. **Since then:** `scripts/01_download_data.R` reproduces the download. It fetches a file only if the file is missing, checks it against the recorded checksum, and never overwrites a raw file. |
| **File facts** | **File names:** as listed at the top. **Sizes, SHA-256 checksums, rows and columns:** see the Download record below, written by `scripts/01_download_data.R`. |
| **What it covers** | **One row:** one of five imputed versions ("implicates") of one family. Each family appears in five rows. `YY1` is the family ID, and `Y1` is the family ID times 10 plus the implicate number, so 11–15 are family 1. **Family:** the "primary economic unit": the economically dominant single person or couple in a household, plus everyone in the household who is financially interdependent with them. **Period:** survey year 2025. Income questions ask about calendar year 2024 (for example, "in 2024?"), and the data dictionary adjusts this "lagged income" to survey-year dollars. All dollar variables are inflation-adjusted to 2025 dollars. **Place:** the United States. **Population:** U.S. families. The weights for each implicate add up to 128.6 million households. **How collected:** computer-assisted interviews, 69% of them by telephone and 7% in Spanish, conducted by NORC. Participation was voluntary. **Sample design:** "dual-frame", meaning two samples combined. The first is a random area sample of 3,188 interviews. The second is a list sample of 1,179 interviews, drawn from IRS tax records to over-represent wealthy families. That makes 4,367 interviews in total. |
| **Known limits** | **Who is missing:** (1) People on the Forbes list of the 400 wealthiest Americans are excluded by design. (2) Seven families whose net worth reached the Forbes-list level were removed from the public data for privacy. That leaves 4,360 of 4,367 families. (3) Wealthy households are less likely to respond. The list sample and the weights partly correct for this. **Values altered for privacy:** continuous variables were rounded, small or unusual categories were collapsed, data were "blurred by other means intentionally not specified", and some cases had key values set to missing and re-imputed. There is no key showing which values were altered. **Imputation:** missing answers were filled in five times. Analyses must combine the five implicates; treating the 21,800 rows as independent families understates uncertainty. The landing page warns: "Failure to account for the imputations and the complex sample design will result in incorrect estimation of standard errors." **Weights:** the sample is deliberately not equal-probability, because wealthy families are oversampled. Unweighted results do not describe U.S. families; use the weight `WGT`. **Skew and outliers:** wealth and income are highly skewed, so means are sensitive to a few cases; medians are more robust. Public-data results may differ slightly from the Federal Reserve's published report, because some report weights were trimmed and the public data were altered for privacy. **Unit:** data describe the family, not individuals. Assets cannot in general be split among family members. **Timing:** income is for 2024, while assets and debts are as of the 2025 interview. **Definitions over time:** the 2025 questionnaire changed from 2022; for example, a new answer for financial emergencies, "work more or get another job", was added; the education-loan section was reworked; and the pandemic questions were replaced with questions about financial challenges in general. The publisher's "Changes for 2025 (PDF)", https://www.federalreserve.gov/econres/files/2025_scf_changes.pdf (reviewed 2026-12-09), lists the questions that are new in 2025:
<br>• economic experiences compared with a year earlier, and challenges meeting usual expenses (missed payments, struggling to afford food);
<br>• unpaid caregiving given and received;
<br>• overnight hospitalization and health limitations;
<br>• home insurance;
<br>• education-loan consolidation, program type and payment status, and past student loans;
<br>• vacation spending and total spending over the last 12 months;
<br>• friends or relatives who may rely on the family in an emergency;
<br>• telework;
<br>• Social Security of other household members;
<br>• how a windfall equal to one month's income would be split;
<br>• type of public assistance;
<br>• financial support received from relatives or friends in 2024;
<br>• expected chance of living to 75;
<br>• health-insurance payment by someone outside the family unit.
<br>These items have no earlier-year equivalent, so they cannot be compared over time. Past extract variables have also been recoded, for example `EDUC`, so comparisons with earlier years need care. |

<!-- >>> download record (written by scripts/01_download_data.R) >>> -->
## Download record

*Written automatically by `scripts/01_download_data.R`; do not edit by hand.*
*Last run: 2026-12-09 13:51:03 PST.*

| File (in data/raw/) | Address | Obtained (date and time) | Size (bytes) | SHA-256 checksum |
|---|---|---|---|---|
| `scfp2025excel.zip` | https://www.federalreserve.gov/econres/files/scfp2025excel.zip | 2026-12-09 13:42:27 PST (file timestamp) | 2,148,297 | `183d1ecb39c83bd3c5bd7d69ee28ae2f96a23c2d8311650126c3c3bdbc126fb8` |
| `SCFP2025.csv` | unzipped from `scfp2025excel.zip` | 2026-12-09 13:42:31 PST (file timestamp) | 21,202,688 | `8f6de8f528de484eeca6eb01a19566a0f084ba21452c1198e8eebf03fc43a8f8` |
| `bulletin.macro.txt` | https://www.federalreserve.gov/econres/files/bulletin.macro.txt | 2026-12-09 13:42:27 PST (file timestamp) | 168,270 | `c94aa215f1293d84c3c99452dcc587659df1145fa37791fe42fb5931404173e0` |

**Data file `SCFP2025.csv`:** 21,800 rows and 362 columns. Each family appears in five rows (five imputations), so the rows represent 4,360 families.

To check the raw files are untouched, run `shasum -a 256 data/raw/*` and compare with the table above.
<!-- <<< download record <<< -->
