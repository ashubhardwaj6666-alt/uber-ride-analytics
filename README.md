# Uber Ride Analytics — Bangalore, August 2026

Analysis of 100,000 Uber ride bookings across Bangalore to find where rides are being
lost, when demand peaks, what drives revenue, and which pickup zones need more driver
supply — to turn raw booking data into operational recommendations.

![Dashboard overview](screenshots/Overview.png)

*3 more dashboard pages (Cancellations & Risk, Revenue & Quality, Home) are in
`screenshots/`, and the full interactive report is in `Uber_analysis_dashboard.pbix`
(open with Power BI Desktop, free).*

---

## Problem statement

An Uber ops team wants to know: **why do 38% of bookings fail to convert into a completed
ride, and where should we focus first?** This project answers that using SQL for
aggregation and Python for exploration and visualization, then presents the findings in
an interactive dashboard.

## Dataset

| | |
|---|---|
| Rows | 100,000 bookings |
| Period | August 1–31, 2026 |
| Vehicle types | 7 (Mini, Auto, Bike, eBike, Prime Sedan, Prime Plus, Prime SUV) |
| Pickup zones | 50 |
| Unique customers | 94,592 |
| Source | `data/Uber_Data.csv` |

**Data dictionary (key columns):**

| Column | Description |
|---|---|
| `Booking Status` | Success, Cancelled by Customer, Cancelled by Driver, No Driver Found, Incomplete |
| `Avg VTAT` | Vehicle time to arrival (mins) — **only populated for Success rows** |
| `Avg CTAT` | Customer time to arrival/trip duration (mins) — **only populated for Success rows** |
| `Booking Value` | Fare in ₹ — **only populated for Success rows** |
| `Ride Distance` | Trip distance in km — **only populated for Success rows** |
| `Reason for cancelling by Customer` | Populated only when a customer cancelled |
| `Incomplete Rides Reason` | Populated only when status = Incomplete |

**Known data quirk:** VTAT, CTAT, Booking Value, Ride Distance, and both rating columns
are null for exactly the 38,000 non-Success rows — this is structural (those metrics
can't exist for a ride that didn't happen), not missing/dirty data. It does mean those
fields can only be analyzed *within* completed rides, not compared across booking
statuses.

## Tools used

- **SQL** — 14 aggregation and business-question queries (`sql/SQL Query.sql`)
- **Python** (pandas, matplotlib) — exploratory analysis and charts (`python/eda_analysis.ipynb`)
- **Power BI** — interactive dashboard
- **GitHub** — version control and portfolio hosting

## Repo structure

```
uber-ride-analytics/
├── data/
│   └── Uber_Data.csv
├── sql/
│   └── SQL Query.sql          # 14 queries: completion, cancellations, timing, revenue, ratings, customers
├── python/
│   └── eda_analysis.ipynb     # exploratory analysis + charts
├── charts/                    # 10 exported PNGs from the notebook, referenced below
├── screenshots/                # 4 Power BI dashboard pages
├── Uber_analysis_dashboard.pbix
└── README.md
```

## Key insights

1. **Overall completion rate is 62%** — 62,000 of 100,000 bookings became a completed ride; 38,000 did not.
2. **Driver-side cancellations are the single largest failure mode (18% of all bookings)** — more than double customer cancellations (7%) and larger than "No Driver Found" (8%) and "Incomplete" (5%) combined.
3. **Vehicle type barely affects completion rate.** Completion ranges only from 61.0% (eBike) to 62.4% (Mini) — a 1.4-point spread. Vehicle type is not where the reliability problem lives; location and driver behavior are bigger levers (see #5).
4. **Top customer cancellation reasons are evenly split** across "Change of plans" (1,585), "Driver is not moving towards pickup" (1,576), "Driver asked to cancel" (1,553), and "Wrong address" (1,502) — no single reason dominates, which suggests fixes need to span both product (address accuracy) and driver ops (movement toward pickup).
5. **Ramamurthy Nagar, Devanahalli, and Sarjapur Road are the riskiest pickup zones**, each with 39–40% non-completion — noticeably worse than the platform average of 38%, and the clearest target for added driver supply.
6. **Demand is bimodal, not all-day.** Bookings cluster into a mid-day window (~8am–2pm) and an evening peak (~5pm–9pm, peaking at 17:00 with 10,478 bookings) with a gap in between — completion rate dips slightly at 14:00 (61.2%, the daily low).
7. **Mini and Auto drive the most total revenue** (₹6.92M and ₹6.68M respectively) simply on completed-ride volume, even though average fare per ride is nearly flat across vehicle types (₹483–₹490).
8. **Ratings don't vary meaningfully by vehicle type** — driver ratings sit at 4.57–4.58 and customer ratings at 4.37–4.39 across all seven categories, suggesting service quality is consistent platform-wide rather than vehicle-dependent.
9. **94.5% of customers only booked once** in this one-month window (max 4 rides per customer) — repeat-customer completion/cancellation comparisons in this analysis are directional, not statistically robust, and shouldn't be over-cited.

## Charts

*Full-resolution versions of all 10 charts are in `charts/`; generated from `python/eda_analysis.ipynb`.*

| | |
|---|---|
| ![Booking outcomes](charts/01_booking_outcomes.png) **Booking outcomes** — supports #1, #2 | ![Completion rate by vehicle type](charts/02_completion_by_vehicle.png) **Completion rate by vehicle type** — supports #3 |
| ![Customer cancellation reasons](charts/03_cancellation_reasons.png) **Customer cancellation reasons** — supports #4 | ![Top risk pickup locations](charts/06_top_risk_locations.png) **Top risk pickup locations** — supports #5 |
| ![Bookings by hour](charts/04_bookings_by_hour.png) **Bookings by hour** — supports #6 | ![Completion rate by hour](charts/04b_completion_by_hour.png) **Completion rate by hour** — supports #6 |
| ![Revenue by vehicle type](charts/05_revenue_by_vehicle.png) **Revenue by vehicle type** — supports #7 | ![Avg fare by vehicle type](charts/05b_avg_fare_by_vehicle.png) **Avg fare by vehicle type** — supports #7 |
| ![Driver rating by vehicle type](charts/07_driver_rating_by_vehicle.png) **Driver rating by vehicle type** — supports #8 | ![Customer rating by vehicle type](charts/07b_customer_rating_by_vehicle.png) **Customer rating by vehicle type** — supports #8 |

## Recommendations

- **Prioritize driver-side cancellations, not customer-side.** At 18% of all bookings, this is the largest lever — investigate why drivers cancel (see driver-side reason data if/when available) rather than optimizing for customer retention flows.
- **Deploy additional driver supply to the top 3–5 risk zones** (Ramamurthy Nagar, Devanahalli, Sarjapur Road) rather than spreading supply evenly — these zones convert 2 points worse than platform average.
- **Don't over-invest in vehicle-type-specific fixes.** Since completion rate and ratings are nearly flat across vehicle types, the ROI on a vehicle-specific reliability program is likely low compared to a location- or time-based one.
- **Investigate the 14:00 dip and the demand gap (2pm–5pm)** — worth checking whether this is a driver shift-change window that's under-covered.

## Limitations

- Single-month snapshot (August 2026) — no way to check seasonality or trend over time.
- No driver-side cancellation *reason* column exists, only customer-side — recommendation #1 above is a hypothesis to validate with more data, not a finding from this dataset.
- Repeat-customer analysis is based on a small subgroup (5.5% of customers) — see insight #9.

## How to reproduce

1. Load `data/Uber_Data.csv` into a MySQL-compatible database as a table named `rides`.
2. Run `sql/SQL Query.sql` for the aggregate business-question queries.
3. Open `python/eda_analysis.ipynb` in Jupyter/VS Code to reproduce the charts.
4. Open `Uber_analysis_dashboard.pbix` in Power BI Desktop (free download) to explore the interactive dashboard, or browse static pages in `screenshots/`.
