# NYC Yellow Taxi ETL and Star Schema

An ETL project that cleans NYC Yellow Taxi trip records (January 2024, about 2.96M rows), models them as a star schema in SQL Server, and analyzes demand, locations and payment behavior.

## Pipeline

```mermaid
flowchart LR
    A[Parquet source] --> B[Cleaning with pandas]
    B --> C[Dimensions and fact table]
    C --> D[(SQL Server DW)]
    C --> E[CSV summaries for Power BI]
```

## Data Model

![Star schema](Star%20schema%20%283%29.webp)

| Table | Description |
|---|---|
| FactTrips | One row per trip: distance, duration, speed, fares and surcharges |
| DimDate | Calendar attributes, including weekend flag |
| DimTime | One row per second of the day |
| DimVendor | Technology vendor |
| DimLocation | Taxi zone IDs |
| DimPaymentType | Payment method |

## Data Cleaning

| Step | Rows affected |
|---|---|
| Trips outside January 2024 removed | 618 |
| Zero or negative distance, duration, fare or total removed | 95,014 |
| Speed above 100 mph removed | 964 |
| Distance outliers flagged, not removed | 2,867 |
| Invalid or missing passenger count filled with the median | 145,672 |
| **Rows after cleaning** | **2,868,028** |

Missing rate codes and store-and-forward flags are filled with the mode, missing surcharges and airport fees with zero. A `calculated_total` column is added to check `total_amount`.

## Tech Stack

Python · pandas · NumPy · SQLAlchemy · pyodbc · SQL Server · Power BI

## Repository Contents

| File | Purpose |
|---|---|
| `NYC YELLOW TAXI (2).ipynb` | Cleaning, modeling, loading and analysis |
| `DW Taxi.sql` | Creates the `TaxiDataWarehouse` database and `dw` schema |
| `Star schema (3).webp` | Data model diagram |

## Getting Started

**Prerequisites:** Python 3, Jupyter, SQL Server (Express is enough) and ODBC Driver 17.

1. Download `yellow_tripdata_2024-01.parquet` from the [NYC TLC Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page) page.
2. Install dependencies: `pip install pandas numpy pyarrow sqlalchemy pyodbc jupyter`
3. Run `DW Taxi.sql` in SQL Server Management Studio. **It drops any existing `TaxiDataWarehouse` database first.**
4. Update the file paths and server name in the notebook, then run it.

## Future Improvements

- Split the notebook into reusable Python modules
- Add taxi zone names to `DimLocation`
- Orchestrate the pipeline with Airflow
- Add automated data quality tests
