-- PRAGMA foreign_keys = OFF;

DROP TABLE IF EXISTS SPECIAL_AUTHORIZATION;
DROP TABLE IF EXISTS LIABILITY_WAIVER;
DROP TABLE IF EXISTS TRAINING_MODULE_COMPLETION;
DROP TABLE IF EXISTS INCIDENT_PHOTO;
DROP TABLE IF EXISTS INCIDENT_REPORT;
DROP TABLE IF EXISTS MAINTENANCE_RECORD;
DROP TABLE IF EXISTS STAFF_HUB_ASSIGNMENT;
DROP TABLE IF EXISTS STAFF;
DROP TABLE IF EXISTS SUSPENSION;
DROP TABLE IF EXISTS FEE;
DROP TABLE IF EXISTS VIOLATION;
DROP TABLE IF EXISTS RESERVATION;
DROP TABLE IF EXISTS VEHICLE_LOCATION;
DROP TABLE IF EXISTS HUB;
DROP TABLE IF EXISTS VEHICLE;
DROP TABLE IF EXISTS MEMBERSHIP_CARD;
DROP TABLE IF EXISTS MEMBER;
DROP TABLE IF EXISTS MEMBERSHIP_TIER;

-- PRAGMA foreign_keys = ON;

CREATE TABLE MEMBERSHIP_TIER (
    tier_id INTEGER PRIMARY KEY,
    tier_name TEXT NOT NULL UNIQUE,
    max_reservations_per_week INTEGER,
    max_checkout_duration_hours INTEGER NOT NULL,
    renewal_period_years INTEGER NOT NULL
);

CREATE TABLE MEMBER (
    member_id INTEGER PRIMARY KEY,
    cuny_id_number TEXT NOT NULL UNIQUE,
    campus_email TEXT NOT NULL UNIQUE,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone_number TEXT,
    street TEXT,
    city TEXT,
    state TEXT,
    zip_code TEXT,
    drivers_license_number TEXT,
    driver_license_expiration TEXT,
    member_type TEXT NOT NULL CHECK (member_type IN ('Student','Faculty','Staff')),
    registration_date TEXT NOT NULL,
    account_status TEXT NOT NULL CHECK (account_status IN ('Active','Suspended','Inactive')),
    tier_id INTEGER NOT NULL,
    FOREIGN KEY (tier_id) REFERENCES MEMBERSHIP_TIER(tier_id)
);

CREATE TABLE MEMBERSHIP_CARD (
    card_id INTEGER PRIMARY KEY,
    card_number TEXT NOT NULL UNIQUE,
    issue_date TEXT NOT NULL,
    expiration_date TEXT NOT NULL,
    card_status TEXT NOT NULL CHECK (card_status IN ('Active','Expired','Disabled')),
    member_id INTEGER NOT NULL,
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
);

CREATE TABLE VEHICLE (
    vehicle_id INTEGER PRIMARY KEY,
    make TEXT NOT NULL,
    model TEXT NOT NULL,
    year INTEGER NOT NULL,
    color TEXT,
    license_plate_number TEXT NOT NULL UNIQUE,
    vehicle_type TEXT NOT NULL CHECK (vehicle_type IN ('Sedan','SUV','Scooter','Bike','Cargo Van')),
    fuel_power_type TEXT NOT NULL CHECK (fuel_power_type IN ('Gasoline','Electric','Hybrid')),
    seating_capacity INTEGER,
    current_mileage REAL DEFAULT 0,
    vehicle_status TEXT NOT NULL CHECK (vehicle_status IN ('Available','Checked Out','Maintenance','Retired')),
    restricted_flag INTEGER DEFAULT 0 CHECK (restricted_flag IN (0,1)),
    last_inspection_date TEXT,
    last_inspection_mileage REAL
);

CREATE TABLE HUB (
    hub_id INTEGER PRIMARY KEY,
    hub_name TEXT NOT NULL UNIQUE,
    campus_address TEXT NOT NULL UNIQUE,
    gps_latitude REAL,
    gps_longitude REAL,
    total_parking_spots INTEGER,
    open_time TEXT NOT NULL,
    close_time TEXT NOT NULL,
    has_charging_station INTEGER DEFAULT 0 CHECK (has_charging_station IN (0,1))
);

CREATE TABLE VEHICLE_LOCATION (
    vehicle_id INTEGER PRIMARY KEY,
    hub_id INTEGER NOT NULL,
    spot_number TEXT NOT NULL,
    parked_since TEXT NOT NULL,
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id),
    FOREIGN KEY (hub_id) REFERENCES HUB(hub_id),
    UNIQUE (hub_id, spot_number)
);

CREATE TABLE RESERVATION (
    reservation_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    vehicle_id INTEGER NOT NULL,
    pickup_hub_id INTEGER NOT NULL,
    return_hub_id INTEGER NOT NULL,
    requested_vehicle_type TEXT CHECK (requested_vehicle_type IN ('Sedan','SUV','Scooter','Bike','Cargo Van')),
    scheduled_pickup_time TEXT NOT NULL,
    scheduled_return_time TEXT NOT NULL,
    actual_pickup_time TEXT,
    actual_return_time TEXT,
    odometer_pickup REAL,
    odometer_return REAL,
    reservation_status TEXT NOT NULL CHECK (reservation_status IN ('Active','Completed','Cancelled')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id),
    FOREIGN KEY (pickup_hub_id) REFERENCES HUB(hub_id),
    FOREIGN KEY (return_hub_id) REFERENCES HUB(hub_id),
    UNIQUE (member_id, scheduled_pickup_time)
);

CREATE TABLE VIOLATION (
    violation_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    reservation_id INTEGER NOT NULL,
    violation_type TEXT NOT NULL CHECK (violation_type IN ('Late Return','Unpaid Fee','Damage','Suspended')),
    violation_date TEXT NOT NULL,
    fee_amount REAL,
    is_resolved INTEGER DEFAULT 0 CHECK (is_resolved IN (0,1)),
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    FOREIGN KEY (reservation_id) REFERENCES RESERVATION(reservation_id),
    UNIQUE (member_id, violation_date, violation_type)
);

CREATE TABLE FEE (
    fee_id INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL,
    fee_type TEXT NOT NULL CHECK (fee_type IN ('Late Fee','Damage Fee','Other')),
    amount REAL NOT NULL,
    assessed_date TEXT NOT NULL,
    paid_status TEXT NOT NULL DEFAULT 'Unpaid' CHECK (paid_status IN ('Paid','Unpaid')),
    notes TEXT,
    FOREIGN KEY (reservation_id) REFERENCES RESERVATION(reservation_id),
    UNIQUE (reservation_id, fee_type)
);

CREATE TABLE SUSPENSION (
    suspension_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT,
    reason TEXT,
    active_flag INTEGER DEFAULT 1 CHECK (active_flag IN (0,1)),
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    UNIQUE (member_id, start_date)
);

CREATE TABLE STAFF (
    employee_id INTEGER PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('Fleet Manager','Hub Attendant','Maintenance Technician','Customer Service')),
    email TEXT NOT NULL UNIQUE,
    phone_number TEXT,
    hire_date TEXT NOT NULL
);

CREATE TABLE STAFF_HUB_ASSIGNMENT (
    employee_id INTEGER NOT NULL,
    hub_id INTEGER NOT NULL,
    assignment_start_date TEXT NOT NULL,
    assignment_end_date TEXT,
    PRIMARY KEY (employee_id, hub_id),
    FOREIGN KEY (employee_id) REFERENCES STAFF(employee_id),
    FOREIGN KEY (hub_id) REFERENCES HUB(hub_id),
    UNIQUE (employee_id, assignment_start_date)
);

CREATE TABLE MAINTENANCE_RECORD (
    maintenance_id INTEGER PRIMARY KEY,
    vehicle_id INTEGER NOT NULL,
    performed_by_staff_id INTEGER NOT NULL,
    maintenance_date TEXT NOT NULL,
    maintenance_type TEXT NOT NULL CHECK (maintenance_type IN ('Inspection','Repair','Routine Service')),
    description TEXT,
    cost REAL,
    mileage_at_service REAL,
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id),
    FOREIGN KEY (performed_by_staff_id) REFERENCES STAFF(employee_id)
);

CREATE TABLE INCIDENT_REPORT (
    incident_id INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL,
    reviewed_by_staff_id INTEGER,
    incident_description TEXT NOT NULL,
    date_reported TEXT NOT NULL,
    severity_level TEXT NOT NULL CHECK (severity_level IN ('Minor','Moderate','Severe')),
    follow_up_action TEXT,
    review_status TEXT NOT NULL DEFAULT 'Pending' CHECK (review_status IN ('Pending','Reviewed')),
    FOREIGN KEY (reservation_id) REFERENCES RESERVATION(reservation_id),
    FOREIGN KEY (reviewed_by_staff_id) REFERENCES STAFF(employee_id)
);

CREATE TABLE INCIDENT_PHOTO (
    photo_id INTEGER PRIMARY KEY,
    incident_id INTEGER NOT NULL,
    photo_path_or_url TEXT NOT NULL,
    upload_time TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (incident_id) REFERENCES INCIDENT_REPORT(incident_id)
);

CREATE TABLE TRAINING_MODULE_COMPLETION (
    completion_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    module_name TEXT NOT NULL,
    completion_date TEXT NOT NULL,
    expiration_date TEXT,
    status TEXT NOT NULL DEFAULT 'Completed' CHECK (status IN ('Completed','Expired')),
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    UNIQUE (member_id, module_name)
);

CREATE TABLE LIABILITY_WAIVER (
    waiver_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    waiver_type TEXT NOT NULL CHECK (waiver_type IN ('Scooter','Bike')),
    signed_date TEXT NOT NULL,
    expiration_date TEXT,
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Expired')),
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    UNIQUE (member_id, waiver_type)
);

CREATE TABLE SPECIAL_AUTHORIZATION (
    authorization_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL,
    approved_by_staff_id INTEGER NOT NULL,
    vehicle_type TEXT NOT NULL CHECK (vehicle_type IN ('Sedan','SUV','Scooter','Bike','Cargo Van')),
    authorization_reason TEXT,
    granted_date TEXT NOT NULL,
    expires_date TEXT,
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Expired')),
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    FOREIGN KEY (approved_by_staff_id) REFERENCES STAFF(employee_id),
    UNIQUE (member_id, vehicle_type)
);