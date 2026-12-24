# Data Modeling Architecture and Definitions

## Overview

This document outlines a data modeling approach for an analytics environment. The goal is to create a clear, maintainable pipeline that:

- Preserves raw source data
- Captures historical change when necessary
- Provides denormalized operational datasets for efficient querying
- Delivers curated presentation models for analytics and reporting

The modeling flow follows this general structure:

```text
Source → Staging → Historical (optional) → Denormalized Core (OBT) → Presentation
```

### Medallion Mapping

| Medallion tier | Modeling layers |
|---|---|
| Bronze | Source |
| Silver | Staging, Historical (optional), Denormalized Core (OBT) |
| Gold | Presentation |

Each layer serves a specific purpose and keeps transformations organized, reusable, and understandable.

Layers and database objects are not the same. It may take multiple dbt models to create an object, and a layer may require multiple dbt models. Layers are abstractions that simplify talking about a process, not a prescription for how many database objects are needed.

## Core Definitions

### Model

A **model** refers to a dbt model: a SQL file (with optional Jinja templating) that defines a dataset to be built in the data warehouse.

Models represent transformations of upstream data and are the primary building blocks of a dbt project.

### Materialization

**Materialization** defines how a dbt model exists in the warehouse.

| Materialization | Description |
|---|---|
| `table` | Physically stored table |
| `view` | Query-defined virtual table |
| `incremental` | Table updated with new records |
| `ephemeral` | Temporary logic used during query compilation |

Not every model results in a physical database object; some exist only as compiled logic within downstream models.

### Data Model

A **data model** describes how data is structured and reshaped to support a specific analytical outcome.

Examples include:

- Dimensional models
- Wide operational tables
- Aggregated datasets
- Reporting datasets

### Slowly Changing Dimensions (SCD)

**Slowly Changing Dimensions** are a modeling technique introduced by the Kimball framework for tracking changes in dimensional attributes over time.

Although originally associated with fact/dimension modeling, SCD techniques are now widely used to track historical changes across many types of tables.

| Type | New record | Changed record | History |
|---|---|---|---|
| Type 1 | Insert | Overwrite the existing record | Not preserved |
| Type 2 | Insert | Insert a new record and expire the previous record | Fully preserved |

### Data Mart

A **data mart** is a curated portion of a warehouse that organizes data by business domain.

Examples:

- Finance
- Product
- Customer
- Marketing

Data marts simplify data access and help enforce access controls and organizational structure.

### Normalization

**Normalization** is the process of structuring data to minimize redundancy and maintain relational integrity (1NF, 2NF, 3NF, etc.).

This approach is commonly used in OLTP systems, where transactional efficiency is the primary goal.

### Denormalization

**Denormalization** refers to flattening or widening data structures to reduce joins and improve analytical query performance.

This approach is common in OLAP systems, where read performance and simplicity are prioritized.

## Data Modeling Pipeline

### Source Layer (Raw Data)

The source layer represents raw data ingested from operational systems. Data lands exactly as it exists in the source system, without transformation.

Benefits:

- Reduces extract complexity
- Improves troubleshooting
- Provides a clear representation of source system data within the warehouse
- Preserves the original state of operational data

Operational systems often produce fragmented or incomplete views of data due to differing priorities. The warehouse provides a consistent environment optimized for analytics.

### Staging Layer

The staging layer is the first step in the modeling process. Staging models standardize source data before it enters deeper transformation layers.

Typical transformations include:

- Renaming fields
- Casting data types
- Standardizing formats
- Basic cleaning

Business logic **does not** belong in this layer.

The purpose of staging is to make source data easier and safer to use throughout the dbt project.

### Historical Layer (Optional)

The historical layer captures data changes using Type 2 Slowly Changing Dimensions.

Capturing historical records early in the pipeline allows the business to retain complete historical context and make modeling decisions later without losing information.

Benefits include:

- Ability to reconstruct past states of data
- Flexibility when defining downstream models
- Efficient historical storage

Historical tables also perform well in Snowflake because Type 2 tables primarily append records, updating existing rows only to expire them. This aligns well with Snowflake's micro-partitioning architecture.

This layer is optional, but historical data that is not captured cannot be recreated later.

#### Surrogate Keys

Surrogate keys are introduced in this layer, or in the denormalized core layer if the historical layer is skipped.

They serve to:

- Abstract away from volatile natural keys
- Maintain consistent relationships across systems
- Preserve original source identifiers while protecting downstream models from source system changes

### Denormalized Core Models (Operational Business Tables)

The next layer creates wide, denormalized models representing core business objects. These models are referred to as **Operational Business Tables (OBTs)**.

Lookup tables and related datasets are joined together so downstream analytics does not require complex join logic.

Examples of business objects:

- Customer
- Order
- Subscription
- Product

These models typically represent the current active state of entities (for example, by filtering historical records to the current version).

#### Why This Works Well

Snowflake uses a columnar storage architecture, meaning only the columns being queried are scanned. As a result, wide tables are often efficient to query and simplify analytical workflows.

Creating these denormalized models also centralizes transformation logic, reducing duplication across downstream models.

### Common Intermediate Modeling Patterns

Several modeling patterns are commonly used within the transformation layers to keep logic reusable and maintainable.

#### Aggregates (AGG)

Aggregated tables summarize detailed records to reduce data volume and improve query performance.

Example uses:

- Daily revenue
- Monthly active users
- Product sales summaries

#### Enhancement Models

Enhancement models combine or enrich datasets from multiple systems. They help unify information across organizational systems.

#### Mapping Tables (Bridge Tables)

Mapping models define relationships between entities that may not exist directly in source systems.

Examples:

- Cross-system ID mappings
- Business hierarchy mappings
- Product classification structures

These tables often contain critical logic and must be carefully maintained.

#### Pivot / Unpivot

These transformations reshape data structure:

- **Pivot** converts rows into columns
- **Unpivot** converts columns into rows

These techniques are often used to standardize datasets for analytics.

### Presentation Layer

The presentation layer delivers curated datasets designed for analytical consumption or a specific use. This layer commonly includes dimension tables, fact tables, and reports.

#### Dimension Tables

Dimension tables describe business entities.

Examples:

- Customer
- Product
- Account
- Geography

#### Fact Tables

Fact tables capture measurable business events.

Examples:

- Orders
- Transactions
- Website events
- Revenue

#### Why Dimensional Modeling

Kimball dimensional modeling remains effective because it:

- Performs well in BI tools
- Is widely understood by analysts across the industry
- Provides predictable and stable analytical structures

Common BI tools that benefit from this modeling style include:

- Power BI
- Tableau
- Sigma

#### Reports

Reports deliver fully prepared datasets designed for specific use cases. Unlike relational models, report datasets are typically non-relational and purpose-built.

Examples include:

- Finance reporting tables
- Transaction trial reports
- Machine learning feature tables
- Operational extracts

These datasets are often delivered as single wide tables optimized for a specific consumer or system.

## Data Mart Organization

Presentation models and reports are typically organized into domain-driven data marts.

Examples include:

- Finance mart
- Customer mart
- Product mart
- Marketing mart

Domain-driven organization provides:

- Clear data ownership
- Logical data grouping
- Simplified access control (RBAC)
- Streamlined data delivery
