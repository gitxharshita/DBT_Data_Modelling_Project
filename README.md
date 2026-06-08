# DBT Data Modelling Project

A comprehensive data transformation project using **dbt (data build tool)** and **Databricks** implementing the medallion architecture (bronze, silver, gold layers) for enterprise-grade data modeling and analytics.

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Project Setup](#project-setup)
- [Running the Project](#running-the-project)
- [Project Structure](#project-structure)
- [Data Models](#data-models)
- [Data Sources](#data-sources)
- [Testing](#testing)
- [Key Features](#key-features)
- [Contributing](#contributing)

## 🎯 Project Overview

This project demonstrates a production-ready data transformation pipeline using dbt with Databricks as the data warehouse. The project implements the **medallion architecture** (also known as the lambda architecture), which organizes data into three layers:

- **Bronze Layer**: Raw data ingestion and minimal transformations
- **Silver Layer**: Cleaned, deduplicated, and validated data
- **Gold Layer**: Aggregated, business-ready analytics tables

The project includes comprehensive data quality tests, macro-based transformations, and snapshot tracking for historical data changes.

## 🏗️ Architecture

### Medallion Pattern

```
┌─────────────────────────────────────────────────────────┐
│                    Source Systems                        │
│         (Databricks Source Schema)                       │
└──────────────────────┬──────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│              BRONZE LAYER (Raw)                          │
│  • Minimal transformations                              │
│  • 1:1 copy of source data                             │
│  • Tables: dim_customer, dim_date, etc.               │
└──────────────────────┬──────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│              SILVER LAYER (Cleaned)                      │
│  • Data quality rules applied                           │
│  • Deduplication and validation                         │
│  • Tables: silver_returninfo, silver_salesinfo        │
└──────────────────────┬──────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│              GOLD LAYER (Analytics)                      │
│  • Business-ready aggregations                          │
│  • Snapshots for historical tracking                    │
│  • Tables: source_gold_items (snapshot)               │
└─────────────────────────────────────────────────────────┘
```

## 📦 Prerequisites

- Python 3.8 or higher
- dbt 1.11.x
- Databricks account and workspace
- Databricks SQL endpoint
- Git

## 🚀 Project Setup

### 1. Clone the Repository

```bash
git clone https://github.com/gitxharshita/DBT_Data_Modelling_Project.git
cd DBT_Data_Modelling_Project
```

### 2. Create Virtual Environment

```bash
# Windows
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# macOS/Linux
python -m venv .venv
source .venv/bin/activate
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure Databricks Connection

Create or update `dbt_project_dev/profiles.yml`:

```yaml
dbt_project_dev:
  outputs:
    dev:
      catalog: dbt_tutorial_dev
      host: your-databricks-host.cloud.databricks.com
      http_path: /sql/1.0/warehouses/your-warehouse-id
      schema: default
      threads: 1
      token: YOUR_DATABRICKS_TOKEN_HERE
      type: databricks
    prod:
      catalog: dbt_tutorial_prod
      host: your-databricks-host.cloud.databricks.com
      http_path: /sql/1.0/warehouses/your-warehouse-id
      schema: default
      threads: 1
      token: YOUR_DATABRICKS_TOKEN_HERE
      type: databricks
  target: dev
```

**Note:** Never commit `profiles.yml` with credentials. Use environment variables or Databricks secret scopes.

## 🏃 Running the Project

### Navigate to Project Directory

```bash
cd dbt_project_dev
```

### Run All Models and Tests

```bash
# Development environment
dbt build --target dev

# Production environment
dbt build --target prod
```

### Individual Commands

```bash
# Parse and compile models
dbt parse

# Run models only
dbt run

# Run tests only
dbt test

# Run specific model
dbt run --select bronze_customer

# Run specific model and downstream
dbt run --select +model_name

# Generate documentation
dbt docs generate

# View documentation
dbt docs serve

# Clean artifacts
dbt clean
```

## 📁 Project Structure

```
DBT_Data_Modelling_Project/
├── dbt_project_dev/                    # Main dbt project
│   ├── dbt_project.yml                # Project configuration
│   ├── profiles.yml                   # Databricks connection config
│   ├── models/                        # Data models
│   │   ├── bronze/                    # Raw data layer
│   │   │   ├── bronze_customer.sql
│   │   │   ├── bronze_date.sql
│   │   │   ├── bronze_product.sql
│   │   │   ├── bronze_returns.sql
│   │   │   ├── bronze_sales.sql
│   │   │   ├── bronze_store.sql
│   │   │   └── properties.yml
│   │   ├── silver/                    # Cleaned data layer
│   │   │   ├── silver_returninfo.sql
│   │   │   └── silver_salesinfo.sql
│   │   ├── gold/                      # Analytics layer
│   │   │   └── source_gold_items.sql
│   │   └── source/
│   │       └── sources.yml            # Source definitions
│   ├── tests/                         # Data quality tests
│   │   ├── generic/
│   │   │   └── generic_non_negative.sql
│   │   └── non_negative_test.sql
│   ├── macros/                        # Reusable SQL macros
│   │   ├── generate_schema.sql
│   │   └── multiply.sql
│   ├── snapshots/                     # Historical snapshots
│   │   └── gold_items.yml
│   ├── seeds/                         # Static data files
│   │   └── lookup.csv
│   ├── analyses/                      # Ad-hoc analyses
│   │   ├── 1_explore.sql
│   │   ├── jinja-*.sql
│   │   ├── query_macro.sql
│   │   └── target_variables.sql
│   ├── logs/                          # dbt execution logs
│   ├── target/                        # Compiled models and manifest
│   └── README.md                      # Project documentation
├── .gitignore
├── requirements.txt
└── README.md                          # This file
```

## 📊 Data Models

### Bronze Layer (Raw Data)

Direct copies of source data with minimal transformation:

| Model | Description | Source |
|-------|-------------|--------|
| `bronze_customer` | Customer dimension data | `dim_customer` |
| `bronze_date` | Date dimension data | `dim_date` |
| `bronze_product` | Product dimension data | `dim_product` |
| `bronze_store` | Store dimension data | `dim_store` |
| `bronze_returns` | Returns fact table | `fact_returns` |
| `bronze_sales` | Sales fact table | `fact_sales` |

### Silver Layer (Cleaned & Validated)

Cleaned and deduplicated data with business logic:

| Model | Description | Key Logic |
|-------|-------------|-----------|
| `silver_returninfo` | Return information with business rules applied | Validation, deduplication |
| `silver_salesinfo` | Sales information with transformations | Aggregation, cleansing |

### Gold Layer (Analytics Ready)

Business-ready aggregations and snapshots:

| Model | Type | Description |
|-------|------|-------------|
| `source_gold_items` | Snapshot | Historical tracking of item changes over time |

## 📚 Data Sources

Source data is located in `dbt_project_dev/models/source/sources.yml`:

```yaml
sources:
  - name: source
    database: '{{ target.catalog }}'
    schema: source
    tables:
      - dim_customer
      - dim_date
      - dim_product
      - dim_store
      - fact_returns
      - fact_sales
      - items
```

**Database:** Databricks  
**Catalogs:**
- Development: `dbt_tutorial_dev`
- Production: `dbt_tutorial_prod`

## ✅ Testing

The project includes comprehensive data quality tests:

### Generic Tests (Reusable)
- `non_negative` - Validates numeric values are non-negative
- `not_null` - Validates required fields are populated
- `unique` - Validates primary keys
- `accepted_values` - Validates categorical constraints

### Custom Tests
- `non_negative_test.sql` - Custom validation for gross amounts

### Running Tests

```bash
# Run all tests
dbt test

# Run tests for specific model
dbt test --select bronze_customer

# Run specific test
dbt test --select generic_non_negative
```

### Test Coverage

Tests are defined in `models/bronze/properties.yml`:
- All primary keys (unique, not null)
- Fact table foreign keys (not null)
- Numeric validation (non-negative amounts)
- Accepted values (e.g., country validation for stores)

## 🌟 Key Features

✨ **Medallion Architecture** - Industry-standard data layering pattern  
✨ **Data Quality Testing** - Comprehensive test coverage for data integrity  
✨ **Snapshots** - Historical tracking of slowly changing dimensions  
✨ **Macros** - Reusable SQL functions for common transformations  
✨ **Documentation** - Auto-generated dbt docs  
✨ **Multi-target Configuration** - Dev and prod environments  
✨ **Modular Design** - Organized models by layer and domain  

## 🔧 Configuration

Key project settings in `dbt_project.yml`:

```yaml
models:
  dbt_project_dev:
    bronze:
      +materialized: table
      +schema: bronze
    silver:
      +materialized: table
      +schema: silver
    gold:
      +materialized: table
      +schema: gold
```

**Materialization Strategy:**
- **Tables** - Used for all layers for query performance
- **Views** - Can be customized per model if needed

## 📖 Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [Databricks SQL Guide](https://docs.databricks.com/sql/language-manual/)
- [Medallion Architecture Guide](https://databricks.com/glossary/medallion-architecture)

## 🤝 Contributing

Contributions are welcome! Please:

1. Create a feature branch (`git checkout -b feature/your-feature`)
2. Make your changes
3. Test thoroughly (`dbt test`)
4. Commit with clear messages (`git commit -m "Add feature description"`)
5. Push to your fork (`git push origin feature/your-feature`)
6. Submit a Pull Request

## 📝 License

This project is part of a DBT Bootcamp learning initiative.

## 👤 Author

**Harshita**  
GitHub: [@gitxharshita](https://github.com/gitxharshita)

---

**Last Updated:** June 2026  
**dbt Version:** 1.11.11  
**Platform:** Databricks