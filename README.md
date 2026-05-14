# TechWheels Phase 2 Database Project

## Project Overview

TechWheels is a campus vehicle-sharing database application created for **CSCI 331 – Database Systems, Phase 2**. The system manages members, membership tiers, vehicles, hubs, reservations, fees, violations, suspensions, staff assignments, maintenance records, incident reports, liability waivers, training modules, and special vehicle authorizations.

The project demonstrates a normalized relational database design, SQL implementation, sample data population, CRUD operations, and report generation through a Python application connected to SQLite.

---

## Team Members

- Alisha Ahmad
- Marilyn Echeverria

---

## Technologies Used

- **Python 3**
- **SQLite**
- **SQL**
- **Visual Studio Code**

Python's built-in `sqlite3` library is used to connect the application to the database.

---

## Project Files

```text
TechWheels_Phase2/
│
├── app.py              # Python application with menu-based database features
├── schema.sql          # CREATE TABLE statements and database schema
├── data.sql            # INSERT statements for sample data
├── queries.sql         # SELECT, UPDATE, DELETE, and report queries
├── sample_data.sql     # Backup/sample data file if needed
├── techwheels.db       # SQLite database file, created after setup
└── README.md           # Project documentation
```

> Note: Use `data.sql` as the main sample data file. Do not run both `data.sql` and `sample_data.sql` if they contain the same primary key IDs, because that can cause duplicate key errors.

---

## Database Design Summary

The database includes the following main relations:

- `MEMBERSHIP_TIER`
- `MEMBER`
- `MEMBERSHIP_CARD`
- `VEHICLE`
- `HUB`
- `VEHICLE_LOCATION`
- `RESERVATION`
- `VIOLATION`
- `FEE`
- `SUSPENSION`
- `STAFF`
- `STAFF_HUB_ASSIGNMENT`
- `MAINTENANCE_RECORD`
- `INCIDENT_REPORT`
- `INCIDENT_PHOTO`
- `TRAINING_MODULE_COMPLETION`
- `LIABILITY_WAIVER`
- `SPECIAL_AUTHORIZATION`

The final schema follows 3NF. In the normalized design:

- `operating_hours` was removed from `HUB` because `open_time` and `close_time` are stored separately.
- `member_id` was removed from `FEE` because it can be retrieved through `RESERVATION`.
- `member_id` was removed from `INCIDENT_REPORT` because it can also be retrieved through `RESERVATION`.

---

## Features Implemented

### Database Setup

The application can initialize the database by running:

1. `schema.sql` to create the tables
2. `data.sql` to insert sample records

### Create Operations

The project supports creating records such as:

- Registering a new member
- Creating a reservation
- Adding membership cards, waivers, training records, fees, violations, and incident reports through SQL examples

### Read Operations

The project includes queries to retrieve:

- Available vehicles
- Active reservations
- Suspended members
- Vehicles parked at a hub
- Members missing required training
- Vehicles due for inspection
- Unpaid fees
- Unresolved violations

### Update Operations

The project includes updates such as:

- Updating a member tier
- Updating vehicle status
- Marking fees as paid
- Marking violations as resolved
- Checking out and checking in vehicles
- Updating reservation status

### Delete / Soft Delete Operations

The project includes delete and soft-delete examples such as:

- Cancelling a reservation
- Retiring a vehicle
- Removing an incident photo
- Removing a hub assignment entered in error

### Reports

The project includes report queries such as:

- Fleet utilization report by hub
- Member activity report
- Maintenance cost report per vehicle
- Violation trend report by month and type
- Fee revenue report

---

## How to Run the Project

### 1. Open the Project in VS Code

Open the folder that contains:

```text
app.py
schema.sql
data.sql
queries.sql
```

### 2. Make Sure `app.py` References the Correct SQL Files

Inside `app.py`, the setup function should run:

```python
run_sql_file("schema.sql")
run_sql_file("data.sql")
```

If your file is named `schema.sql`, do not use `schemas.sql`.

### 3. Run the Python App

In the VS Code terminal, run:

```bash
python app.py
```

If your computer uses `python3`, run:

```bash
python3 app.py
```

### 4. Use the Menu

Example menu options may include:

```text
1. Setup/reset database
2. Create: Register new member
3. Read: View available vehicles
4. Create: Make reservation
5. Update: Change vehicle status
6. Delete: Cancel reservation
7. Delete: Remove incident photo
8. Report: Fleet utilization by hub
9. Advanced search: Search vehicles by type
10. Exit
```

Start by selecting the setup option so the database is created and populated with sample data.

---

## Running SQL Manually

You can also run the SQL files manually using SQLite.

```bash
sqlite3 techwheels.db < schema.sql
sqlite3 techwheels.db < data.sql
```

To open the database:

```bash
sqlite3 techwheels.db
```

Then inside SQLite, you can run:

```sql
.tables
SELECT * FROM MEMBER;
SELECT * FROM VEHICLE;
SELECT * FROM RESERVATION;
```

---

## Example Demo Flow

For the video demonstration, a simple flow is:

1. Show the project files in VS Code.
2. Run `python app.py`.
3. Select setup/reset database.
4. Show available vehicles.
5. Register a new member.
6. Make a reservation.
7. Update a vehicle status.
8. Cancel a reservation.
9. Generate the fleet utilization report.
10. Explain how the SQL files support the project requirements.

---

## Notes

- The application uses SQLite-friendly SQL syntax.
- `ENUM` was replaced with `TEXT CHECK (...)`.
- `YEAR` was replaced with `INTEGER`.
- Boolean values are stored as `0` and `1`.
- Dates and times are stored as text in SQLite-compatible formats.
- Some advanced features, such as authentication, notifications, and full automated business rules, may be listed as proposed or optional

---

## Academic Integrity / AI Usage Note

AI tools were used as a supplemental resource for debugging, organizing SQL files, generating sample queries, and helping structure the Python database application. The final SQL, database design, and application behavior were reviewed and adjusted to match the TechWheels project requirements.
