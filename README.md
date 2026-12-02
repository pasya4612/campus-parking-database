# Campus Parking Database

A relational database for campus parking transactions, designed from the Database Management coursework reports on data modeling, normalization, relational algebra and triggers (ITS, 2026).

## Project

A six-entity relational model supports parking registrants, vehicles, vehicle types, zones, attendants, and transactions. Operational data support analysis of occupancy, lengthy parking sessions, staff activity, vehicle-type demand and vehicle parking history.

The MySQL/MariaDB implementation preserves the report's five trigger objectives: initialize rate, validate zone capacity, calculate rounded duration/fee, reserve a slot on entry and restore it on exit. It also enforces vehicle-zone type compatibility and one active transaction per vehicle.

The SQL and editable models follow the coursework reports; demonstration records are synthetic.

## Results

The implementation was verified using MariaDB 10.4.32. All ten regression checks passed, including capacity reservation and restoration, duration rounding, duplicate active sessions and historical tariff handling. A sample 9-hour 15-minute motorcycle session was billed as 10 hours at Rp2,000 per hour, totaling Rp20,000. See [`docs/verification.md`](docs/verification.md) for the occupancy analysis and test results.

## Files

- `models/CampusParking.drawio` — editable ERD, conceptual and physical models.
- `models/pdm.dbml` — editable physical data model.
- `sql/01_schema.sql` — keys, relationships, constraints and indexes.
- `sql/02_triggers.sql` — entry and exit business rules.
- `sql/03_seed.sql` — deterministic test data.
- `sql/04_analysis.sql` — the five report scenarios plus an occupancy KPI.
- `tests/regression.sql` — regression checks for slot and payment consistency.

## Usage

Create a fresh empty local database `campus_parking_demo` using MySQL or MariaDB (do not run in an existing database). From a terminal at the repository root:

```bash
mysql -u root -p -e "CREATE DATABASE campus_parking_demo;"
mysql -u root -p campus_parking_demo < sql/01_schema.sql
mysql -u root -p campus_parking_demo < sql/02_triggers.sql
mysql -u root -p campus_parking_demo < sql/03_seed.sql
mysql -u root -p campus_parking_demo < sql/04_analysis.sql
mysql -u root -p campus_parking_demo < tests/regression.sql
```

In MySQL Workbench or phpMyAdmin, open each SQL file and execute it in order within the new database.

## Design decisions

Original report used MAX(id)+1 ID triggers; the reconstruction uses AUTO_INCREMENT for concurrent insert safety. The zone stores total and available slots as distinct columns. One unique generated column prevents duplicate active vehicle parking. Tariffs are captured at entry to preserve the historical fee if the rate table changes. This is a teaching/demo system, not an operational access-control system.
