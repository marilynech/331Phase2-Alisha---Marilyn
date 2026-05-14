-- PRAGMA foreign_keys = ON; -- disabled for non-SQLite engines

INSERT INTO MEMBERSHIP_TIER VALUES
(1, 'Basic', 3, 6, 2),
(2, 'Premium', 7, 24, 2),
(3, 'Faculty/Staff', NULL, 72, 2);

INSERT INTO MEMBER VALUES
(1, 'C10001', 'jsmith@cuny.edu', 'John', 'Smith', '718-555-0101',
 '123 Main St', 'Brooklyn', 'NY', '11201', 'DL123456', '2027-06-01',
 'Student', '2024-09-01', 'Active', 1),
(2, 'C10002', 'amartinez@cuny.edu', 'Ana', 'Martinez', '718-555-0102',
 '456 Park Ave', 'Queens', 'NY', '11354', 'DL789012', '2026-11-15',
 'Student', '2024-09-01', 'Active', 2),
(3, 'C10003', 'bwong@cuny.edu', 'Brian', 'Wong', '718-555-0103',
 '789 Ocean Ave', 'Bronx', 'NY', '10451', NULL, NULL,
 'Student', '2024-09-01', 'Active', 1),
(4, 'C10004', 'lchen@cuny.edu', 'Lisa', 'Chen', '718-555-0104',
 '321 Flatbush Ave', 'Brooklyn', 'NY', '11217', 'DL345678', '2028-03-20',
 'Faculty', '2023-08-15', 'Active', 3),
(5, 'C10005', 'mjones@cuny.edu', 'Marcus', 'Jones', '718-555-0105',
 '654 Grand Concourse', 'Bronx', 'NY', '10452', 'DL901234', '2025-12-31',
 'Student', '2024-01-10', 'Suspended', 1);

INSERT INTO MEMBERSHIP_CARD VALUES
(1, 'MC-0001', '2024-09-01', '2026-09-01', 'Active', 1),
(2, 'MC-0002', '2024-09-01', '2026-09-01', 'Active', 2),
(3, 'MC-0003', '2024-09-01', '2026-09-01', 'Active', 3),
(4, 'MC-0004', '2023-08-15', '2025-08-15', 'Expired', 4),
(5, 'MC-0005', '2024-01-10', '2026-01-10', 'Disabled', 5);

INSERT INTO VEHICLE VALUES
(1, 'Toyota', 'Camry', 2022, 'Blue', 'NYC-1111', 'Sedan', 'Gasoline', 5, 12400.00, 'Available', 0, '2025-01-10', 12100.00),
(2, 'Honda', 'CR-V', 2023, 'White', 'NYC-2222', 'SUV', 'Hybrid', 7, 8900.00, 'Available', 0, '2025-02-15', 8700.00),
(3, 'Vespa', 'GTS', 2023, 'Red', 'NYC-3333', 'Scooter', 'Gasoline', 1, 3200.00, 'Available', 1, '2025-03-01', 3100.00),
(4, 'Trek', 'FX3', 2022, 'Black', 'NYC-4444', 'Bike', 'Electric', 1, 500.00, 'Maintenance', 0, '2024-11-01', 480.00),
(5, 'Ford', 'Transit', 2021, 'Gray', 'NYC-5555', 'Cargo Van', 'Gasoline', 2, 45000.00, 'Available', 1, '2025-01-20', 44500.00),
(6, 'Nissan', 'Leaf', 2023, 'Green', 'NYC-6666', 'Sedan', 'Electric', 5, 6100.00, 'Available', 0, '2025-03-10', 5900.00),
(7, 'Toyota', 'RAV4', 2022, 'Silver', 'NYC-7777', 'SUV', 'Hybrid', 5, 18700.00, 'Checked Out', 0, '2024-12-05', 18400.00);

INSERT INTO HUB VALUES
(1, 'Main Campus Hub', '160 Convent Ave, New York, NY 10031', 40.819722, -73.950278, 20, '07:00:00', '22:00:00', 1),
(2, 'North Campus Hub', '180 Convent Ave, New York, NY 10031', 40.820500, -73.949800, 15, '07:00:00', '20:00:00', 0),
(3, 'Downtown Hub', '199 Chambers St, New York, NY 10007', 40.714722, -74.008889, 10, '06:00:00', '23:00:00', 1),
(4, 'Queens Hub', '65-30 Kissena Blvd, Queens, NY 11367', 40.736944, -73.820000, 12, '08:00:00', '21:00:00', 0);

INSERT INTO VEHICLE_LOCATION VALUES
(1, 1, 'A01', '2025-04-10 09:00:00'),
(2, 1, 'A02', '2025-04-11 14:30:00'),
(3, 2, 'B01', '2025-04-12 10:00:00'),
(4, 2, 'B02', '2025-03-15 08:00:00'),
(5, 3, 'C01', '2025-04-09 16:00:00'),
(6, 3, 'C02', '2025-04-13 11:00:00');

INSERT INTO STAFF VALUES
(1, 'Diana', 'Torres', 'Fleet Manager', 'dtorres@techwheels.edu', '718-555-0201', '2021-06-01'),
(2, 'Kevin', 'Park', 'Hub Attendant', 'kpark@techwheels.edu', '718-555-0202', '2022-09-15'),
(3, 'Sandra', 'Okafor', 'Maintenance Technician', 'sokafor@techwheels.edu', '718-555-0203', '2023-01-10'),
(4, 'James', 'Rivera', 'Customer Service', 'jrivera@techwheels.edu', '718-555-0204', '2022-03-20'),
(5, 'Priya', 'Nair', 'Hub Attendant', 'pnair@techwheels.edu', '718-555-0205', '2023-08-01');

INSERT INTO STAFF_HUB_ASSIGNMENT VALUES
(2, 1, '2022-09-15', NULL),
(5, 2, '2023-08-01', NULL),
(3, 1, '2023-01-10', '2024-12-31'),
(4, 3, '2022-03-20', NULL);

INSERT INTO RESERVATION VALUES
(1, 1, 1, 1, 1, 'Sedan',
 '2025-04-14 09:00:00', '2025-04-14 15:00:00',
 '2025-04-14 09:05:00', '2025-04-14 16:30:00',
 12400.00, 12450.00, 'Completed', '2025-04-13 20:00:00'),
(2, 2, 2, 1, 2, 'SUV',
 '2025-04-15 10:00:00', '2025-04-15 18:00:00',
 '2025-04-15 10:10:00', '2025-04-15 18:05:00',
 8900.00, 8960.00, 'Completed', '2025-04-14 18:00:00'),
(3, 3, 6, 3, 1, 'Sedan',
 '2025-04-16 08:00:00', '2025-04-16 12:00:00',
 '2025-04-16 08:15:00', NULL,
 6100.00, NULL, 'Active', '2025-04-15 22:00:00'),
(4, 4, 5, 3, 4, 'Cargo Van',
 '2025-04-17 09:00:00', '2025-04-17 17:00:00',
 '2025-04-17 09:00:00', '2025-04-17 17:30:00',
 45000.00, 45080.00, 'Completed', '2025-04-16 12:00:00'),
(5, 1, 7, 1, 3, 'SUV',
 '2025-04-18 11:00:00', '2025-04-18 17:00:00',
 '2025-04-18 11:00:00', NULL,
 18700.00, NULL, 'Active', '2025-04-17 10:00:00'),
(6, 5, 1, 1, 1, 'Sedan',
 '2025-02-10 09:00:00', '2025-02-10 15:00:00',
 '2025-02-10 09:00:00', '2025-02-10 16:10:00',
 12300.00, 12360.00, 'Completed', '2025-02-09 18:00:00'),
(7, 5, 2, 1, 1, 'SUV',
 '2025-03-12 10:00:00', '2025-03-12 18:00:00',
 '2025-03-12 10:00:00', '2025-03-12 19:00:00',
 8800.00, 8875.00, 'Completed', '2025-03-11 18:00:00'),
(8, 5, 5, 3, 4, 'Cargo Van',
 '2025-04-19 09:00:00', '2025-04-19 17:00:00',
 '2025-04-19 09:00:00', '2025-04-19 18:15:00',
 45090.00, 45180.00, 'Completed', '2025-04-18 12:30:00');

INSERT INTO VIOLATION VALUES
(1, 1, 1, 'Late Return', '2025-04-14', 25.00, 1),
(2, 5, 6, 'Late Return', '2025-02-10', 25.00, 0),
(3, 5, 7, 'Late Return', '2025-03-12', 25.00, 0),
(4, 5, 8, 'Late Return', '2025-04-19', 25.00, 0),
(5, 4, 4, 'Damage', '2025-04-17', 150.00, 0),
(6, 5, 8, 'Unpaid Fee', '2025-04-20', 50.00, 0);

INSERT INTO FEE VALUES
(1, 1, 'Late Fee', 25.00, '2025-04-14', 'Paid', 'Returned 90 minutes late'),
(2, 6, 'Late Fee', 25.00, '2025-02-10', 'Unpaid', 'Returned 70 minutes late'),
(3, 7, 'Late Fee', 25.00, '2025-03-12', 'Unpaid', 'Returned 60 minutes late'),
(4, 8, 'Late Fee', 25.00, '2025-04-19', 'Unpaid', 'Returned 75 minutes late'),
(5, 4, 'Damage Fee', 150.00, '2025-04-18', 'Unpaid', 'Scratch on rear bumper');

INSERT INTO SUSPENSION VALUES
(1, 5, '2025-04-20', '2025-05-20', '3 late returns within 6 months', 1);

INSERT INTO MAINTENANCE_RECORD VALUES
(1, 1, 3, '2025-01-10', 'Inspection', 'Routine 3-month inspection', 75.00, 12100.00),
(2, 4, 3, '2025-03-15', 'Repair', 'Replaced brake pads', 120.00, 480.00),
(3, 2, 3, '2025-02-15', 'Inspection', 'Routine inspection passed', 75.00, 8700.00),
(4, 5, 3, '2025-01-20', 'Routine Service', 'Oil change and tire rotation', 90.00, 44500.00);

INSERT INTO INCIDENT_REPORT VALUES
(1, 4, 1, 'Member reported a scratch on the rear bumper upon return', '2025-04-17', 'Minor', 'Damage fee assessed', 'Reviewed'),
(2, 3, NULL, 'Vehicle not returned at scheduled time; member unreachable', '2025-04-16', 'Moderate', NULL, 'Pending');

INSERT INTO INCIDENT_PHOTO VALUES
(1, 1, '/photos/incident_1_photo1.jpg', '2025-04-17 18:00:00'),
(2, 1, '/photos/incident_1_photo2.jpg', '2025-04-17 18:05:00');

INSERT INTO TRAINING_MODULE_COMPLETION VALUES
(1, 1, 'Scooter Basics', '2024-09-05', '2025-09-05', 'Completed'),
(2, 2, 'Scooter Basics', '2024-09-06', '2025-09-06', 'Completed'),
(3, 3, 'Workplace Safety', '2024-09-07', '2025-09-07', 'Completed'),
(4, 4, 'Cargo Van Training', '2023-08-20', '2024-08-20', 'Expired');

INSERT INTO LIABILITY_WAIVER VALUES
(1, 1, 'Scooter', '2024-09-01', '2026-09-01', 'Active'),
(2, 2, 'Scooter', '2024-09-01', '2026-09-01', 'Active'),
(3, 3, 'Bike', '2024-09-01', '2026-09-01', 'Active');

INSERT INTO SPECIAL_AUTHORIZATION VALUES
(1, 4, 1, 'Cargo Van', 'Faculty moving equipment between campuses', '2024-08-01', '2026-08-01', 'Active'),
(2, 2, 1, 'Scooter', 'Premium member with completed scooter training', '2024-09-10', '2026-09-10', 'Active');