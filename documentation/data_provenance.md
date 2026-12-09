# Data Provenance

| File (in data/raw/) | Publisher | URL | Date accessed | License / terms of use | How the publisher collected it | Citation |
|---|---|---|---|---|---|---|
| `scfp2025excel.zip` | Board of Governors of the Federal Reserve System | https://www.federalreserve.gov/econres/files/scfp2025excel.zip (listed as "CSV extract data" on the landing page, https://www.federalreserve.gov/econres/scfindex.htm; last updated 11/18/2026) | 2026-12-09 | Public domain: "Unless otherwise indicated, information on Board's website is in the public domain and may be copied and distributed without permission. Please cite to the Board as the source." (https://www.federalreserve.gov/disclaimer.htm) | 2025 Survey of Consumer Finances, a normally triennial cross-sectional survey of U.S. families, sponsored by the Federal Reserve Board with the U.S. Treasury; interviews conducted by NORC at the University of Chicago; families selected at random across all economic strata; participation voluntary. This file is the Summary Extract: summary variables used in the Federal Reserve report, all dollar amounts inflation-adjusted to 2025 dollars. | Board of Governors of the Federal Reserve System. (2026). *2025 Survey of Consumer Finances* [Data set]. https://doi.org/10.17016/8799.1 |
| `SCFP2025.csv` | Board of Governors of the Federal Reserve System | Unzipped, unchanged, from `scfp2025excel.zip` (the zip's only file) | 2026-12-09 | Same as above | Same as above. Missing answers were filled in five times by multiple imputation, so each family appears in five rows ("implicates"). Per the publisher: 4,367 families interviewed; 7 removed for privacy, leaving 4,360 families and 21,800 rows. | Same as above |
| `bulletin.macro.txt` | Board of Governors of the Federal Reserve System | https://www.federalreserve.gov/econres/files/bulletin.macro.txt (listed as "SAS macro - Variable Definitions (TXT)" on the landing page; last updated 11/18/2026). The address without "www." redirects here. | 2026-12-09 | Same as above | Data dictionary: SAS code the Federal Reserve uses to build the summary extract variables from the full survey. | Same as above |

## File fingerprints (SHA-256)

A fingerprint changes if even one character of a file changes. Recompute with `shasum -a 256 data/raw/*` to confirm the raw files are untouched.

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `scfp2025excel.zip` | 2,148,297 | `183d1ecb39c83bd3c5bd7d69ee28ae2f96a23c2d8311650126c3c3bdbc126fb8` |
| `SCFP2025.csv` | 21,202,688 | `8f6de8f528de484eeca6eb01a19566a0f084ba21452c1198e8eebf03fc43a8f8` |
| `bulletin.macro.txt` | 168,270 | `c94aa215f1293d84c3c99452dcc587659df1145fa37791fe42fb5931404173e0` |
