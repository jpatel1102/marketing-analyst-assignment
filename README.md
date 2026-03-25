# Marketing Analyst Assignment

## Overview
This repository contains my submission for the **Marketing Analyst Assignment**.  
The project combines advertising performance data from **Facebook, Google, and TikTok**, standardizes it into a unified PostgreSQL reporting layer, and visualizes the results in **Power BI**.

The goal of the assignment is to:
- load the three platform datasets into a cloud or SQL database
- create a unified table for cross-channel analysis
- build a one-page dashboard with key marketing performance insights

---

## Repository Contents

- `marketing-analyst-assignment.sql`  
  SQL script that creates raw staging tables, builds the unified fact table, and creates dashboard-ready summary views.

- `marketing-analyst-assignment-dashboard.pbix`  
  Power BI dashboard file built on top of the SQL reporting layer.

---

## Data Sources
The assignment uses three advertising platform datasets:

- Facebook Ads
- Google Ads
- TikTok Ads

These datasets are first loaded into raw staging tables and then standardized into one combined table for analysis.

---

## SQL Deliverable

The SQL file includes the following parts:

### 1. Raw staging tables
The script creates separate raw tables for:
- `facebook_ads_raw`
- `google_ads_raw`
- `tiktok_ads_raw`

These tables are used for importing the original CSV files.

### 2. Unified fact table
The script creates a combined table called:

- `ads_unified`

This table standardizes the three platforms into a single structure for cross-channel reporting.

### 3. Dashboard-ready summary views
The script creates two main reporting views:

- `ads_daily_summary`  
  Used for daily and channel-level dashboard visuals

- `ads_campaign_summary`  
  Used for campaign-level comparisons and performance analysis

### 4. Example analysis queries
The SQL file also includes example queries for:
- overall channel performance
- top campaigns by conversions
- cross-channel KPI analysis

---

## Dashboard Deliverable

The Power BI dashboard is designed as a **one-page cross-channel performance dashboard**.

### Main dashboard focus
The dashboard highlights:
- total spend
- total impressions
- total clicks
- total conversions
- CTR
- CPC
- ROAS
- performance trends over time
- campaign-level comparisons across channels

### Datasets used in the dashboard
The dashboard is built primarily from:

- `ads_daily_summary` for KPI cards, trends, and channel comparisons
- `ads_campaign_summary` for campaign tables and campaign charts

The raw tables are **not** used directly for visualization.

---

## Tools Used
- **PostgreSQL / pgAdmin** for database setup and SQL transformation
- **Power BI Desktop** for dashboard creation
- **GitHub** for version control and submission

---

## How to Run the Project

### Step 1: Load the raw data
Import the three CSV files into the corresponding raw tables:
- `facebook_ads_raw`
- `google_ads_raw`
- `tiktok_ads_raw`

### Step 2: Run the SQL script
Open `marketing-analyst-assignment.sql` in pgAdmin or another PostgreSQL client and run the script.

This will create:
- `ads_unified`
- `ads_daily_summary`
- `ads_campaign_summary`

### Step 3: Open the Power BI dashboard
Open `marketing-analyst-assignment-dashboard.pbix` in Power BI Desktop.

### Step 4: Connect Power BI to PostgreSQL
Connect the dashboard to your PostgreSQL database and use:
- `ads_daily_summary`
- `ads_campaign_summary`

---

## Key Design Decision
I used a **unified reporting layer** instead of building separate dashboards for each platform. This makes the analysis cleaner and better aligned with the assignment requirement for **integrated cross-channel performance analysis**.

---

## Submission Notes
This repository includes both required deliverables:
1. SQL solution
2. Power BI dashboard

GitHub repository link can be submitted as the final assignment link.

---

## Author
**Jinil Patel**
