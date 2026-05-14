-- PRAGMA foreign_keys = ON; -- commented out for compatibility with SQL Server

-- ============================================================
-- CREATE EXAMPLE: Register a new member
-- ============================================================

INSERT INTO MEMBER (
    member_id, cuny_id_number, campus_email, first_name, last_name,
    phone_number, street, city, state, zip_code,
    drivers_license_number, driver_license_expiration,
    member_type, registration_date, account_status, tier_id
)
VALUES (
    10, 'C10010', 'newmember@cuny.edu', 'New', 'Member',
    '718-555-9999', '100 College Ave', 'New York', 'NY', '10031',
    NULL, NULL, 'Student', DATE('now'), 'Active', 1
);

-- ============================================================
-- READ QUERIES
-- ============================================================

-- Find a member by CUNY ID
SELECT member_id, first_name, last_name, campus_email, account_status, tier_id
FROM MEMBER
WHERE cuny_id_number = 'C10001';

-- List all currently suspended members
SELECT m.member_id, m.first_name, m.last_name,
       m.campus_email, s.start_date, s.end_date, s.reason
FROM MEMBER m
JOIN SUSPENSION s ON m.member_id = s.member_id
WHERE s.active_flag = 1;

-- List members whose membership cards expire within 30 days
SELECT m.first_name, m.last_name, m.campus_email,
       mc.card_number, mc.expiration_date
FROM MEMBER m
JOIN MEMBERSHIP_CARD mc ON m.member_id = mc.member_id
WHERE mc.card_status = 'Active'
  AND mc.expiration_date BETWEEN DATE('now') AND DATE('now', '+30 days');

-- List members who have not completed Scooter Basics training
SELECT m.member_id, m.first_name, m.last_name
FROM MEMBER m
WHERE m.member_id NOT IN (
    SELECT member_id
    FROM TRAINING_MODULE_COMPLETION
    WHERE module_name = 'Scooter Basics'
      AND status = 'Completed'
);

-- List available sedans
SELECT vehicle_id, make, model, year, color,
       license_plate_number, current_mileage
FROM VEHICLE
WHERE vehicle_type = 'Sedan'
  AND vehicle_status = 'Available';

-- List vehicles due for inspection
SELECT vehicle_id, make, model, license_plate_number,
       last_inspection_date, last_inspection_mileage, current_mileage
FROM VEHICLE
WHERE vehicle_status != 'Retired'
  AND (
      last_inspection_date < DATE('now', '-3 months')
      OR (current_mileage - last_inspection_mileage) >= 3000
  );

-- List all vehicles parked at a specific hub
SELECT v.vehicle_id, v.make, v.model, v.vehicle_type,
       vl.spot_number, vl.parked_since
FROM VEHICLE v
JOIN VEHICLE_LOCATION vl ON v.vehicle_id = vl.vehicle_id
WHERE vl.hub_id = 1;

-- List active reservations
SELECT r.reservation_id, m.first_name, m.last_name,
       v.make, v.model, r.scheduled_pickup_time,
       r.scheduled_return_time, r.reservation_status
FROM RESERVATION r
JOIN MEMBER m ON r.member_id = m.member_id
JOIN VEHICLE v ON r.vehicle_id = v.vehicle_id
WHERE r.reservation_status = 'Active';

-- List overdue returns
SELECT r.reservation_id, m.first_name, m.last_name,
       m.campus_email, v.make, v.model,
       r.scheduled_return_time,
       CAST((julianday('now') - julianday(r.scheduled_return_time)) * 24 * 60 AS INTEGER) AS minutes_overdue
FROM RESERVATION r
JOIN MEMBER m ON r.member_id = m.member_id
JOIN VEHICLE v ON r.vehicle_id = v.vehicle_id
WHERE r.reservation_status = 'Active'
  AND r.scheduled_return_time < CURRENT_TIMESTAMP;

-- List unpaid fees with member information through reservation
SELECT f.fee_id, f.fee_type, f.amount, f.assessed_date,
       m.first_name, m.last_name, m.campus_email
FROM FEE f
JOIN RESERVATION r ON f.reservation_id = r.reservation_id
JOIN MEMBER m ON r.member_id = m.member_id
WHERE f.paid_status = 'Unpaid'
ORDER BY f.assessed_date;

-- Find members with 3+ late returns in the sample data period
SELECT m.member_id, m.first_name, m.last_name,
       COUNT(*) AS late_return_count
FROM VIOLATION v
JOIN MEMBER m ON v.member_id = m.member_id
WHERE v.violation_type = 'Late Return'
  AND v.violation_date >= DATE((SELECT MAX(violation_date) FROM VIOLATION), '-6 months')
GROUP BY m.member_id, m.first_name, m.last_name
HAVING COUNT(*) >= 3;

-- ============================================================
-- REPORTING QUERIES
-- ============================================================

-- Fleet utilization report by hub
SELECT h.hub_name,
       COUNT(vl.vehicle_id) AS total_parked,
       h.total_parking_spots,
       ROUND(COUNT(vl.vehicle_id) * 100.0 / h.total_parking_spots, 1) AS occupancy_pct
FROM HUB h
LEFT JOIN VEHICLE_LOCATION vl ON h.hub_id = vl.hub_id
GROUP BY h.hub_id, h.hub_name, h.total_parking_spots
ORDER BY h.hub_name;

-- Member activity report
SELECT m.member_id, m.first_name, m.last_name,
       COUNT(DISTINCT r.reservation_id) AS total_reservations,
       COALESCE(SUM(r.odometer_return - r.odometer_pickup), 0) AS total_miles_driven,
       COUNT(DISTINCT v.violation_id) AS total_violations
FROM MEMBER m
LEFT JOIN RESERVATION r ON m.member_id = r.member_id
                       AND r.reservation_status = 'Completed'
LEFT JOIN VIOLATION v ON m.member_id = v.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY total_reservations DESC;

-- Maintenance cost report per vehicle
SELECT v.vehicle_id, v.make, v.model, v.license_plate_number,
       COUNT(mr.maintenance_id) AS service_count,
       COALESCE(SUM(mr.cost), 0) AS lifetime_maintenance_cost
FROM VEHICLE v
LEFT JOIN MAINTENANCE_RECORD mr ON v.vehicle_id = mr.vehicle_id
GROUP BY v.vehicle_id, v.make, v.model, v.license_plate_number
ORDER BY lifetime_maintenance_cost DESC;

-- Violation trend report by month and type
SELECT strftime('%Y-%m', violation_date) AS month,
       violation_type,
       COUNT(*) AS violation_count
FROM VIOLATION
GROUP BY month, violation_type
ORDER BY month, violation_type;

-- ============================================================
-- UPDATE QUERIES
-- ============================================================

-- Update member tier
UPDATE MEMBER
SET tier_id = 2
WHERE member_id = 1;

-- Update vehicle status
UPDATE VEHICLE
SET vehicle_status = 'Maintenance'
WHERE vehicle_id = 4;

-- Mark a fee as paid
UPDATE FEE
SET paid_status = 'Paid'
WHERE fee_id = 2;

-- Mark a violation as resolved
UPDATE VIOLATION
SET is_resolved = 1
WHERE violation_id = 2;

-- Check out a vehicle
UPDATE RESERVATION
SET actual_pickup_time = CURRENT_TIMESTAMP,
    odometer_pickup = 6100.00
WHERE reservation_id = 3;

UPDATE VEHICLE
SET vehicle_status = 'Checked Out'
WHERE vehicle_id = (
    SELECT vehicle_id
    FROM RESERVATION
    WHERE reservation_id = 3
);

-- Check in a vehicle
UPDATE RESERVATION
SET actual_return_time = CURRENT_TIMESTAMP,
    odometer_return = 6155.00,
    reservation_status = 'Completed'
WHERE reservation_id = 3;

UPDATE VEHICLE
SET current_mileage = 6155.00,
    vehicle_status = 'Available'
WHERE vehicle_id = (
    SELECT vehicle_id
    FROM RESERVATION
    WHERE reservation_id = 3
);

-- ============================================================
-- DELETE / SOFT DELETE QUERIES
-- ============================================================

-- Cancel a reservation instead of deleting history
UPDATE RESERVATION
SET reservation_status = 'Cancelled'
WHERE reservation_id = 5;

-- Retire a vehicle instead of deleting history
UPDATE VEHICLE
SET vehicle_status = 'Retired'
WHERE vehicle_id = 4;

-- Remove a duplicate incident photo
DELETE FROM INCIDENT_PHOTO
WHERE photo_id = 2;

-- Remove a hub assignment entered in error
DELETE FROM STAFF_HUB_ASSIGNMENT
WHERE employee_id = 3
  AND hub_id = 1
  AND assignment_start_date = '2023-01-10';

-- Hard delete a member only if they have no reservations
DELETE FROM MEMBER
WHERE member_id = 10
  AND member_id NOT IN (
      SELECT DISTINCT member_id
      FROM RESERVATION
  );

  -- ============================================================
-- ------------------------------------------------------------
-- CREATE: Issue a new membership card for an existing member
-- ------------------------------------------------------------

INSERT INTO MEMBERSHIP_CARD (
    card_id, card_number, issue_date, expiration_date, card_status, member_id
)
SELECT
    20, 'MC-0020', CAST(GETDATE() AS date), DATEADD(YEAR, 2, CAST(GETDATE() AS date)), 'Active', 2
WHERE NOT EXISTS (
    SELECT 1
    FROM MEMBERSHIP_CARD
    WHERE card_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Record a signed liability waiver
-- ------------------------------------------------------------

INSERT INTO LIABILITY_WAIVER (
    waiver_id, member_id, waiver_type, signed_date, expiration_date, status
)
SELECT
    20, 2, 'Scooter', CAST(GETDATE() AS date), DATEADD(YEAR, 2, CAST(GETDATE() AS date)), 'Active'
WHERE NOT EXISTS (
    SELECT 1
    FROM LIABILITY_WAIVER
    WHERE waiver_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Grant special authorization for a restricted vehicle type
-- ------------------------------------------------------------

INSERT INTO SPECIAL_AUTHORIZATION (
    authorization_id, member_id, approved_by_staff_id, vehicle_type,
    authorization_reason, granted_date, expires_date, status
)
SELECT
    20, 2, 1, 'Cargo Van',
    'Approved for campus event transportation',
    CAST(GETDATE() AS date), DATEADD(YEAR, 1, CAST(GETDATE() AS date)), 'Active'
WHERE NOT EXISTS (
    SELECT 1
    FROM SPECIAL_AUTHORIZATION
    WHERE authorization_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Enroll/record training module completion
-- ------------------------------------------------------------

INSERT INTO TRAINING_MODULE_COMPLETION (
    completion_id, member_id, module_name, completion_date, expiration_date, status
)
SELECT
    20, 2, 'Cargo Van Training', CAST(GETDATE() AS date), DATEADD(YEAR, 1, CAST(GETDATE() AS date)), 'Completed'
WHERE NOT EXISTS (
    SELECT 1
    FROM TRAINING_MODULE_COMPLETION
    WHERE completion_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Add a new vehicle to the fleet
-- ------------------------------------------------------------

INSERT INTO VEHICLE (
    vehicle_id, make, model, year, color, license_plate_number,
    vehicle_type, fuel_power_type, seating_capacity, current_mileage,
    vehicle_status, restricted_flag, last_inspection_date, last_inspection_mileage
)
VALUES (
    20, 'Chevrolet', 'Bolt', 2024, 'White', 'NYC-2020',
    'Sedan', 'Electric', 5, 1500.00,
    'Available', 0, DATE('now'), 1500.00
);


-- ------------------------------------------------------------
-- CREATE: Add a new hub
-- ------------------------------------------------------------

INSERT INTO HUB (
    hub_id, hub_name, campus_address, gps_latitude, gps_longitude,
    total_parking_spots, open_time, close_time, has_charging_station
)
VALUES (
    20, 'South Campus Hub', '500 College Ave, New York, NY 10031',
    40.810000, -73.950000, 18, '07:00:00', '22:00:00', 1
);


-- ------------------------------------------------------------
-- CREATE: Assign a vehicle to a hub parking spot
-- ------------------------------------------------------------

INSERT INTO VEHICLE_LOCATION (
    vehicle_id, hub_id, spot_number, parked_since
)
VALUES (
    20, 20, 'S01', CURRENT_TIMESTAMP
);


-- ------------------------------------------------------------
-- CREATE: Log a maintenance record
-- ------------------------------------------------------------

INSERT INTO MAINTENANCE_RECORD (
    maintenance_id, vehicle_id, performed_by_staff_id, maintenance_date,
    maintenance_type, description, cost, mileage_at_service
)
VALUES (
    20, 20, 3, DATE('now'),
    'Inspection', 'Initial inspection after adding vehicle to fleet',
    75.00, 1500.00
);


-- ============================================================
-- CREATE: MAKE A RESERVATION
-- This checks:
-- 1. member is active
-- 2. vehicle is available
-- 3. vehicle is not already reserved for that time
-- 4. vehicle is not overdue for inspection
-- 5. member has not exceeded weekly reservation limit
-- ============================================================

INSERT INTO RESERVATION (
    reservation_id, member_id, vehicle_id, pickup_hub_id, return_hub_id,
    requested_vehicle_type, scheduled_pickup_time, scheduled_return_time,
    actual_pickup_time, actual_return_time, odometer_pickup, odometer_return,
    reservation_status, created_at
)
SELECT
    20, 2, 6, 3, 1,
    'Sedan', '2025-05-10 10:00:00', '2025-05-10 14:00:00',
    NULL, NULL, NULL, NULL,
    'Active', CURRENT_TIMESTAMP
WHERE EXISTS (
    SELECT 1
    FROM MEMBER
    WHERE member_id = 2
      AND account_status = 'Active'
)
AND EXISTS (
    SELECT 1
    FROM VEHICLE
    WHERE vehicle_id = 6
      AND vehicle_status = 'Available'
)
AND NOT EXISTS (
    SELECT 1
    FROM RESERVATION
    WHERE vehicle_id = 6
      AND reservation_status != 'Cancelled'
      AND scheduled_pickup_time < '2025-05-10 14:00:00'
      AND scheduled_return_time > '2025-05-10 10:00:00'
)
AND NOT EXISTS (
    SELECT 1
    FROM VEHICLE
    WHERE vehicle_id = 6
      AND (
          last_inspection_date < DATE('2025-05-10', '-3 months')
          OR current_mileage - last_inspection_mileage >= 3000
      )
)
AND (
    SELECT COALESCE(mt.max_reservations_per_week, 9999)
    FROM MEMBER m
    JOIN MEMBERSHIP_TIER mt ON m.tier_id = mt.tier_id
    WHERE m.member_id = 2
) > (
    SELECT COUNT(*)
    FROM RESERVATION r
    WHERE r.member_id = 2
      AND strftime('%Y-%W', r.scheduled_pickup_time) = strftime('%Y-%W', '2025-05-10')
);


-- ------------------------------------------------------------
-- CREATE: File a new incident report tied to a reservation
-- ------------------------------------------------------------

INSERT INTO INCIDENT_REPORT (
    incident_id, reservation_id, reviewed_by_staff_id,
    incident_description, date_reported, severity_level,
    follow_up_action, review_status
)
SELECT
    20, 20, NULL,
    'Member reported a warning light during the trip',
    DATE('now'), 'Minor',
    NULL, 'Pending'
WHERE EXISTS (
    SELECT 1
    FROM RESERVATION
    WHERE reservation_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Upload a photo to an incident report
-- ------------------------------------------------------------

INSERT INTO INCIDENT_PHOTO (
    photo_id, incident_id, photo_path_or_url, upload_time
)
SELECT
    20, 20, '/photos/incident_20_warning_light.jpg', CURRENT_TIMESTAMP
WHERE EXISTS (
    SELECT 1
    FROM INCIDENT_REPORT
    WHERE incident_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Record a fee against a reservation
-- ------------------------------------------------------------

INSERT INTO FEE (
    fee_id, reservation_id, fee_type, amount, assessed_date, paid_status, notes
)
SELECT
    20, 20, 'Other', 15.00, DATE('now'), 'Unpaid',
    'Cleaning fee after vehicle return'
WHERE EXISTS (
    SELECT 1
    FROM RESERVATION
    WHERE reservation_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Log a violation against a member tied to a reservation
-- ------------------------------------------------------------

INSERT INTO VIOLATION (
    violation_id, member_id, reservation_id, violation_type,
    violation_date, fee_amount, is_resolved
)
SELECT
    20, 2, 20, 'Unpaid Fee',
    DATE('now'), 15.00, 0
WHERE EXISTS (
    SELECT 1
    FROM RESERVATION
    WHERE reservation_id = 20
);


-- ------------------------------------------------------------
-- CREATE: Create a suspension record
-- ------------------------------------------------------------

INSERT INTO SUSPENSION (
    suspension_id, member_id, start_date, end_date, reason, active_flag
)
VALUES (
    20, 5, DATE('now'), DATE('now', '+30 days'),
    'Exceeded violation threshold', 1
);


-- ============================================================
-- EXTRA UPDATE FEATURES
-- ============================================================

-- Update member contact information
UPDATE MEMBER
SET phone_number = '718-555-7777',
    street = '777 Updated St',
    city = 'Brooklyn',
    state = 'NY',
    zip_code = '11201'
WHERE member_id = 2;


-- Renew an expired membership card
UPDATE MEMBERSHIP_CARD
SET issue_date = DATE('now'),
    expiration_date = DATE('now', '+2 years'),
    card_status = 'Active'
WHERE card_id = 4;


-- Mark a training module as expired
UPDATE TRAINING_MODULE_COMPLETION
SET status = 'Expired'
WHERE expiration_date < DATE('now');


-- Expire a liability waiver
UPDATE LIABILITY_WAIVER
SET status = 'Expired'
WHERE expiration_date < DATE('now');


-- Expire a special authorization
UPDATE SPECIAL_AUTHORIZATION
SET status = 'Expired'
WHERE expires_date < DATE('now');


-- Reassign a vehicle to a different hub spot
UPDATE VEHICLE_LOCATION
SET hub_id = 1,
    spot_number = 'A05',
    parked_since = CURRENT_TIMESTAMP
WHERE vehicle_id = 20;


-- Update incident report after staff review
UPDATE INCIDENT_REPORT
SET reviewed_by_staff_id = 1,
    follow_up_action = 'Customer service contacted member and documented issue',
    review_status = 'Reviewed'
WHERE incident_id = 20;


-- End a staff hub assignment
UPDATE STAFF_HUB_ASSIGNMENT
SET assignment_end_date = DATE('now')
WHERE employee_id = 5
  AND hub_id = 2;


-- ============================================================
-- EXTRA DELETE / SOFT DELETE FEATURES
-- ============================================================

-- Deactivate a lost or stolen membership card
UPDATE MEMBERSHIP_CARD
SET card_status = 'Disabled'
WHERE card_id = 20;


-- Cancel a reservation
UPDATE RESERVATION
SET reservation_status = 'Cancelled'
WHERE reservation_id = 20;


-- Remove a duplicate incident photo
DELETE FROM INCIDENT_PHOTO
WHERE photo_id = 20;


-- Remove a hub assignment entered by mistake
DELETE FROM STAFF_HUB_ASSIGNMENT
WHERE employee_id = 4
  AND hub_id = 3;


-- Soft-delete/remove retired vehicle from active fleet
UPDATE VEHICLE
SET vehicle_status = 'Retired'
WHERE vehicle_id = 20;


-- ============================================================
-- EXTRA SEARCH / FILTER QUERIES
-- ============================================================

-- Multi-filter vehicle search by type, hub, fuel type, and availability
SELECT v.vehicle_id, v.make, v.model, v.vehicle_type,
       v.fuel_power_type, v.vehicle_status,
       h.hub_name, vl.spot_number
FROM VEHICLE v
JOIN VEHICLE_LOCATION vl ON v.vehicle_id = vl.vehicle_id
JOIN HUB h ON vl.hub_id = h.hub_id
WHERE v.vehicle_type = 'Sedan'
  AND v.fuel_power_type = 'Electric'
  AND v.vehicle_status = 'Available'
  AND h.hub_id = 3;


-- List reservations for a specific vehicle
SELECT r.reservation_id, m.first_name, m.last_name,
       r.scheduled_pickup_time, r.scheduled_return_time,
       r.reservation_status
FROM RESERVATION r
JOIN MEMBER m ON r.member_id = m.member_id
WHERE r.vehicle_id = 6
ORDER BY r.scheduled_pickup_time;


-- Retrieve total fees collected in a date range
SELECT fee_type,
       SUM(amount) AS total_assessed,
       SUM(CASE WHEN paid_status = 'Paid' THEN amount ELSE 0 END) AS total_collected,
       SUM(CASE WHEN paid_status = 'Unpaid' THEN amount ELSE 0 END) AS total_outstanding
FROM FEE
WHERE assessed_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY fee_type;


-- List hubs open at a specific time
SELECT hub_id, hub_name, campus_address, open_time, close_time
FROM HUB
WHERE '08:00:00' BETWEEN open_time AND close_time;


-- List hubs with charging stations
SELECT hub_id, hub_name, campus_address
FROM HUB
WHERE has_charging_station = 1;