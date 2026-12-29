# Public Procurement Analysis – Bogotá (SECOP II, 2025)

## Overview
I analyzed public contracts from SECOP II (Colombia's public procurement platform) signed in 2025
by entities based in Bogotá, using SQL Server. The initial dataset contained a table with 95 columns,
from which I selected 17 relevant ones; it also included departmental entities and other categories.
I classified the entities by jurisdiction using a `CASE` statement: out of 115,262 contracts,
101,504 remained, all belonging to entities in Bogotá.

## Key Findings
- **Months:** 37% of contracts are signed in January and February, likely at the start of the fiscal year so they cover most of it.
- **Competition:** Contracts awarded through a competitive process account for only 2.8% of all contracts, but 33.7% of the total value. Their average value is about COP 1,976 million, roughly 18 times that of direct awards.
- **Top 1%:** 1,016 contracts account for 66.1% of the total value. Within this group, only 45.6% of the value went through a competitive process, compared to 33.7% overall: competition increases for large contracts (by about 12 percentage points), but it is still not the majority.
- **Fiscal-year carryover:** 51.4% of contracts end after December 31, 2025. Since the median duration is 272 days, this is not because contracts are especially long.
- **Extensions:** 50.6% of contracts were extended, adding 77 days on average. Among contracts that cross into the next fiscal year, 74.5% had an extension, compared to 25.2% of those that do not. Extensions may push contracts into the next fiscal year, but they are not necessarily the only reason.

## Limitations
- The original end date before each extension is not available, which would have helped clarify the relationship between extensions and fiscal-year carryover.
- Procurement method names are not standardized (e.g., differences in capitalization and accents), so they had to be grouped using `LIKE` patterns.

## Recommendations
- **Data quality:** SECOP does not provide a reliable field indicating the territorial level of each entity; I had to build my own column using a `CASE` statement. Including such a field would make analysis by territorial level much easier.
- **Oversight:** Focus the review on the top 1% of contracts by value. This reduces the number of contracts to review from 101,504 to just 1,016, while still covering 66% of the total contract value. To prioritize further, start with the 527 contracts in that group that did not go through open competition, worth about COP 6 trillion.

## Files
- `01_carga_datos.sql` – Data loading: import of the raw CSV into SQL Server (all columns as text).
- `02_exploracion.sql` – Exploration: column selection, null checks and entity classification by jurisdiction.
- `03_limpieza.sql` – Cleaning: creation of the clean `Contratos` table with proper data types (`TRY_CONVERT`).
- `04_preguntas_negocio.sql` – Business questions: months, competition, duration, top 1%, fiscal-year carryover and extensions.

## Tools
SQL Server 2022 · SSMS · `CASE`, CTEs, window functions (`NTILE`, `PERCENTILE_CONT`), conditional aggregation
