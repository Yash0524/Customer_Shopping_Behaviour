# Customer Shopping Behaviour Analysis

A retail analytics portfolio project that follows one observed purchase per customer from a raw CSV through Python cleaning, MySQL analysis and a Power BI management report.

**Business question.** Which products and customer groups account for observed purchase revenue, and where do differences in spending justify further investigation? The analysis separates purchase volume from basket value, compares subscribers and discount users, and examines the role of prior purchase history.

| Customers | Observed revenue | Mean purchase | Subscribers | Discount usage |
|---:|---:|---:|---:|---:|
| 3,900 | $233,081 | $59.76 | 27.0% | 43.0% |

Clothing and Accessories account for $178,464 (76.6%) of revenue. Blouse, Jewelry and Pants tie for the highest purchase count at 171 each. Subscribers average $59.49 per purchase versus $59.87 among non-subscribers. Review stock availability in the two largest categories, and test subscription benefits against dated repeat-purchase outcomes. [Business findings](reports/BUSINESS_INSIGHTS.md)

## Architecture and data

```mermaid
flowchart LR
    Raw[Raw shopping CSV] --> Python[Jupyter and pandas]
    Python --> Clean[Validated CSV]
    Python -->|Optional transactional load| DB[(MySQL 8)]
    DB --> SQL[20 business queries]
    DB -->|Power Query refresh| BI[Power BI report]
    Clean --> Checks[Independent validation tests]
    SQL --> Findings[Business findings]
    BI --> Findings
```

The supplied CSV contains 3,900 rows, 18 source columns and one unique customer ID per row. It describes age, gender, product, category, purchase amount in USD, location, size, color, season, rating, subscription, delivery, discounts, prior purchase count, payment and frequency. Original publisher, collection method and redistribution terms have not been verified. The cleaned export has 20 columns.

The notebook retains category-median imputation for 37 missing ratings. It standardizes names, checks row and ID duplication, verifies the promo flag matches the discount flag, then removes the redundant flag. Age groups use sample quartiles. Cadence maps equivalent labels to approximate days. Three customer segments use prior purchase counts. Tests compare derived fields, retained source values, grain, spend and imputation against the raw file.

## Project map

```text
.github/workflows/validate.yml
data/
  customer_shopping_behavior.csv
  cleaned_customer_data.csv
notebooks/Customer_Shopping_Behaviour_Analysis.ipynb
sql/
  database_setup.sql
  business_analysis.sql
  data_validation.sql
dashboard/customer_behavior_dashboard_completed_v2.pbix
screenshots/README.md
reports/
  BUSINESS_INSIGHTS.md
  POWER_BI_GUIDE.md
  COMPLETION_REPORT.md
tests/test_customer_data.py
.env.example
.gitignore
requirements.txt
RESUME_AND_INTERVIEW.md
README.md
```

## Run on Windows

From the project root in PowerShell, use CPython 3.14. The explicit interpreter path works even when PowerShell activation scripts are disabled.

```powershell
py -3.14 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m pip check
.\.venv\Scripts\python.exe -m nbconvert --to notebook --execute --inplace notebooks/Customer_Shopping_Behaviour_Analysis.ipynb
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

In VS Code, open the notebook, select the project’s `.venv` Python kernel and choose **Run All**. The default run regenerates the cleaned CSV. Direct dependencies are pinned for the tested interpreter. NumPy is installed through pandas. The notebook uses ipykernel and nbconvert for interactive and command-line execution respectively.

### Optional MySQL analysis

Use MySQL 8 with a setup account allowed to create the project schema and table. The setup file creates `customer_shopping.customer` if missing. Use a dedicated project schema. If using a different schema name, update both database statements in the setup SQL, the command below and the local configuration.

```powershell
$mysql = 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe'
& $mysql --host=localhost --port=3306 --user=your_username --password --execute="source sql/database_setup.sql"
Copy-Item .env.example .env
```

On first setup, edit the ignored `.env` file with the local account, password and database. Quote values containing spaces or comment characters using dotenv syntax. The notebook disables dotenv interpolation and passes password components directly to SQLAlchemy. The load account needs SELECT and INSERT on the prepared table. Use a read-only account for reporting.

```powershell
$env:LOAD_MYSQL = '1'
.\.venv\Scripts\python.exe -m nbconvert --to notebook --execute --inplace notebooks/Customer_Shopping_Behaviour_Analysis.ipynb
Remove-Item Env:\LOAD_MYSQL
& $mysql --host=localhost --port=3306 --user=your_username --password --database=customer_shopping --execute="source sql/data_validation.sql"
& $mysql --host=localhost --port=3306 --user=your_username --password --database=customer_shopping --execute="source sql/business_analysis.sql"
```

An empty project table receives one transactional insert. On rerun, the loader checks all existing values and raises an error if the snapshots differ. To use MySQL Workbench, run the setup script, run the enabled notebook, select `customer_shopping` as the default schema, then execute the two analysis scripts.

The 20 commented queries cover customer count, revenue, basket size, demographics, product, geography, subscription, discounts, shipping, payment, purchase frequency, purchase history and season. The category rankings and largest-basket query preserve ties with DENSE_RANK. [SQL analysis](sql/business_analysis.sql)

## Power BI

Open a copy of the PBIX in Power BI Desktop. Its original connection uses the earlier local MySQL schema. Point the existing customer query to the populated project table, check the model and select **Refresh**. The report includes **Executive Overview**, **Customer Segmentation**, **Product & Pricing** and **Insights**, with hidden item-detail and tooltip pages. The guide records the exact model issues, DAX edits and reconciliation steps. [Power BI guide](reports/POWER_BI_GUIDE.md) · [Screenshot instructions](screenshots/README.md)

## Limitations and next analysis

Previous purchases carry no historical amounts, order dates or quantities. The revenue KPI measures the value of the observed purchases. Cost, margin, causal effects, retention and growth over time require additional data. Collect timestamps and transaction IDs for cohort analysis, product costs for margin analysis and randomized offer assignment for discount evaluation. [Project audit and verification](reports/COMPLETION_REPORT.md) · [Resume and interview preparation](RESUME_AND_INTERVIEW.md)
