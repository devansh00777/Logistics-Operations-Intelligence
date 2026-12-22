# 🚛 FleetFlow Analytics

**End-to-end logistics analytics using PostgreSQL, SQL and Power BI.**

FleetFlow transforms synthetic freight transportation data into an operational reporting and analytics solution for monitoring customer revenue, delivery reliability, route economics, fleet productivity, maintenance and driver safety.

**Dataset:** 85,410 loads and trips · 200 customers · 150 drivers · 120 trucks · 58 routes · 2,920 maintenance records · 170 safety incidents  
**Period:** 2022–2024  
**Stack:** PostgreSQL · SQL · Power BI (DAX)

---

## 💡 Business Objective

A logistics operator needs to balance transportation revenue, operating costs, service reliability and fleet availability while managing safety risks.

FleetFlow addresses six business questions:

- Which customers generate the most revenue, and are they receiving reliable service?
- Which routes generate the highest revenue contribution after fuel costs?
- Which trucks generate the most revenue per mile?
- Which vehicles experience the most maintenance expenditure and downtime?
- Which drivers deliver consistently and operate efficiently?
- Which drivers should be prioritized for safety reviews?

The project uses **synthetic data** to demonstrate an analytical workflow. Its findings represent the simulated operation, not the performance of a real logistics company. No realized cost savings are claimed.

## 🔄 Project Pipeline

```text
Source CSVs
    │
    ▼
PostgreSQL Raw Layer
    │
    ▼
Clean Layer — validation, deduplication and aggregation
    │
    ▼
Reporting Layer — fact and dimension tables
    │
    ├── SQL Business Analysis
    │
    └── Power BI Dashboard
```

1. **Raw layer** — Load the source CSV files into PostgreSQL without changing their original structure.
2. **Clean layer** — Deduplicate delivery events to one row per load, aggregate fuel purchases to trip level, and flag trip and truck assignment status.
3. **Reporting layer** — Prepare fact and dimension tables for logistics reporting, maintaining appropriate data grain to avoid double counting.
4. **SQL analysis** — Use six standalone SQL scripts to investigate customer revenue, route economics, fleet productivity, maintenance, driver performance and safety.
5. **Dashboard** — Connect Power BI to the reporting layer and create DAX measures for management reporting.

## 📊 Power BI Dashboard

### 1. Executive Overview

Provides a high-level view of revenue, service reliability and route economics.

| Visual | Business purpose |
|---|---|
| Total Revenue | Monitor freight revenue |
| Total Loads | Measure transportation volume |
| On-Time Delivery % | Monitor service reliability |
| Revenue Per Mile | Compare revenue efficiency |
| Total Maintenance Cost | Track maintenance expenditure |
| Top 10 Active Customers — Revenue & On-Time Delivery | Compare revenue contribution and service performance |
| Top 5 Routes | Identify routes with the highest estimated fuel margin per mile |
| Bottom 5 Routes | Identify routes with the lowest estimated fuel margin per mile |
| Monthly Revenue Trend | Examine revenue patterns by calendar month for active customers |

<p align="center">
  <img src="images/executive_overview.png" alt="FleetFlow Executive Overview Dashboard" width="100%">
</p>

### 2. Operations & Safety

Focuses on maintenance expenditure, vehicle downtime and driver safety.

| Visual | Business purpose |
|---|---|
| Monthly Maintenance Cost | Identify periods of increased maintenance expenditure |
| Monthly Fleet Downtime | Monitor hours lost to vehicle maintenance |
| Highest Truck Downtime | Rank the five trucks with the most recorded downtime hours |
| Driver Safety Scorecard | Review incident frequency, exposure-normalized incident rate and custom risk score |

<p align="center">
  <img src="images/fleet___operations.png" alt="FleetFlow Operations and Safety Dashboard" width="100%">
</p>

## 🗄️ Data Model

The original operational data contains freight loads, trips, delivery events, fuel purchases, maintenance records and safety incidents, alongside customer, driver, truck, route, trailer and facility reference data.

The Power BI reporting model uses the following core tables:

```text
FACT TABLES
├── fact_loads         — shipment revenue, delivery status and detention
├── fact_trips         — distance, duration, fuel usage and trip performance
├── fact_maintenance   — maintenance cost and downtime hours
└── fact_safety        — safety incidents and incident classifications

DIMENSION TABLES
├── dim_customer
├── dim_route
├── dim_driver
├── dim_truck
└── dim_date
```

The SQL analysis also uses monthly driver and truck performance aggregations.

The model uses shared dimensions to support analysis across relevant facts. Customer, route, driver, vehicle and date filters must be applied according to their valid relationships and each metric's data grain.

## ❓ Business Questions & SQL Analysis

| # | Business question | SQL script |
|---|---|---|
| 1 | Which customers generate the most revenue, and how reliable is their delivery service? | `01_customer_revenue.sql` |
| 2 | Which routes have the highest or lowest contribution after fuel costs? | `02_route_economics.sql` |
| 3 | Which trucks generate the most revenue per mile relative to the fleet? | `03_fleet_productivity.sql` |
| 4 | Which trucks incur the highest maintenance costs and downtime? | `04_maintenance_downtime.sql` |
| 5 | Which drivers perform best in on-time delivery and fuel efficiency? | `05_driver_performance.sql` |
| 6 | Which drivers exhibit the highest safety risk, and why? | `06_safety_risk.sql` |

## 🧰 SQL Techniques

- Data cleaning, deduplication and aggregation
- Joins for integrating operational data
- CTEs for organizing multi-stage queries
- Window functions for performance ranking and comparison
- Conditional aggregation for KPI calculations
- Handling missing values and division by zero

## 📐 Key Metrics

| Metric | Calculation | Business value |
|---|---|---|
| Total Revenue | Sum of load revenue | Freight revenue |
| Total Loads | Count of load records | Shipment volume |
| On-Time Delivery % | On-time loads / Total loads × 100 | Service reliability |
| Total Miles | Sum of actual trip distance | Transportation activity |
| Revenue Per Mile | Total revenue / Total miles | Revenue efficiency |
| Fuel Margin Per Mile | (Revenue − Fuel gallons used × $3.90) / Miles | Estimated revenue contribution after fuel |
| Profit Proxy Per Mile | (Revenue − Recorded fuel cost) / Miles | Revenue contribution after recorded fuel expense |
| Total Maintenance Cost | Sum of maintenance expenditure | Asset maintenance costs |
| Maintenance Cost Per Mile | Maintenance expenditure / Miles | Asset cost efficiency |
| Total Downtime Hours | Sum of maintenance downtime hours | Fleet availability |
| Driver On-Time % | On-time trips / Total trips × 100 | Driver-level service performance |
| Average MPG | Average of trip-level MPG | Average trip fuel efficiency |
| Total Incidents | Count of safety incident records | Incident frequency |
| Incidents per 100K Miles | Incidents / Miles × 100,000 | Safety incident rate normalized for distance |
| Preventable Incident % | Preventable incidents / Total incidents × 100 | Preventable incident share |
| Risk Score | Preventable incidents × 10 + At-fault incidents × 5 + Injury incidents × 20 + Incidents per 100K miles | Custom safety review prioritization |

**Route economics:** The dashboard ranks routes by **Fuel Margin Per Mile**, using a fixed $3.90/gallon fuel-price assumption. A separate profit-proxy measure uses recorded fuel costs. Neither measure represents net profit, because full operating expenses are not deducted.

**Safety scoring:** The risk score is a transparent, rule-based composite measure. Its weights are project assumptions, not validated industry standards. Incident classifications can overlap, so an incident may contribute to multiple score components.

## 🔍 Key Insights

The following observations reflect the synthetic dataset and the displayed Power BI measures.

### 1. Delivery reliability is a major service-quality concern

The simulated operation generated **$262.53M in revenue** from **85,410 loads**, but only **44.61%** of deliveries arrived on time.

- On-time deliveries: 38,102
- Late deliveries: 47,308
- Average revenue per mile: $2.15

High-revenue active customers show similarly low on-time delivery rates. This indicates a service-quality issue worth investigating across both major accounts and the wider operation, rather than assuming customer revenue guarantees reliable delivery.

### 2. Route economics vary substantially after estimated fuel costs

Philadelphia → New York and Minneapolis → Houston generate approximately **$2.10 per mile** after estimated fuel expenditure, compared with approximately **$0.88 per mile** for Las Vegas → New York.

The dashboard highlights the difference in estimated fuel contribution between routes. Further trip-level analysis of recorded fuel costs, freight rates, route distance and other operating expenses would be needed before making pricing or route decisions.

### 3. October has both higher maintenance expenditure and downtime

October records approximately **$545K in maintenance expenditure** and **7,300 hours of fleet downtime**, the highest displayed monthly totals for both metrics.

These values are aggregated by calendar month across the selected years. Maintenance type, vehicle age, utilization and repair duration should be investigated to understand the pattern; the dashboard alone does not establish causality.

### 4. Vehicle downtime identifies assets for maintenance review

The truck with the highest recorded downtime is **TRK00003**, with approximately **1,133 hours**.

Tracking downtime alongside maintenance expenditure helps management identify vehicles for further investigation and assess potential impacts on fleet availability.

### 5. Driver safety can be assessed beyond incident counts

Driver **DRV00058** records seven safety incidents, approximately **0.75 incidents per 100,000 miles**, and a custom risk score of **80.75**.

Distance-normalized incident rates and incident classifications provide more context than raw incident counts alone. These indicators support prioritization for further safety reviews, not automatic conclusions about driver competence.

## ✅ Recommended Business Actions

- **Customer service:** Investigate delivery delays for high-revenue accounts and monitor service reliability across customers.
- **Route economics:** Reconcile estimated fuel expenditure with recorded fuel transactions and assess full operating costs before changing routes or freight rates.
- **Dispatch performance:** Analyze detention, actual trip duration, route distance and vehicle assignment to identify potential causes of late delivery.
- **Fleet maintenance:** Review the maintenance history of high-downtime vehicles and monitor maintenance cost alongside vehicle availability.
- **Safety management:** Investigate incident patterns, normalize by miles travelled and tailor coaching or follow-up reviews to the underlying safety concerns.

These are proposed actions based on simulated findings, not verified business outcomes.

## 🧪 Limitations & Future Improvements

- The dataset is synthetic and may not reflect real-world freight operations.
- Fuel Margin Per Mile uses an assumed fuel price. Actual transaction costs and additional operating expenses should be incorporated for a more complete profitability model.
- The date slicer requires consistent date relationships across load, trip, maintenance and safety facts before all metrics can be compared reliably for the same period.
- Customer-level filtering should only affect metrics with a valid customer relationship; maintenance and safety figures should not be interpreted as customer-specific without an appropriate attribution model.
- Monthly charts aggregate the same calendar month across selected years. A year-month trend could support chronological analysis.
- The custom risk score requires validation and calibration before operational use.
- Further investigation would be required to establish the causes of delays, downtime and safety incidents.

## 📁 Repository Structure

```text
FleetFlow-Analytics/
├── sql/
│   ├── 01_customer_revenue.sql
│   ├── 02_route_economics.sql
│   ├── 03_fleet_productivity.sql
│   ├── 04_maintenance_downtime.sql
│   ├── 05_driver_performance.sql
│   └── 06_safety_risk.sql
├── dashboard/
│   └── Logistics_Operations_Dashboard.pbix
├── images/
│   ├── executive_overview.png
│   └── fleet___operations.png
└── README.md
```

## 🛠️ Tech Stack

| Category | Tools |
|---|---|
| Database & Data Transformation | PostgreSQL |
| Business Intelligence | Power BI |
| Analytical Calculations | SQL and DAX |
| Version Control | Git and GitHub |

---

FleetFlow demonstrates a business-oriented analytics workflow, from operational data preparation to reporting, interpretation and recommended management actions across logistics economics, delivery reliability, fleet operations and safety.
