import sqlite3
import os

DB_NAME = "techwheels.db"


def connect_db():
    conn = sqlite3.connect(DB_NAME)
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def run_sql_file(filename):
    conn = connect_db()
    cursor = conn.cursor()

    with open(filename, "r", encoding="utf-8") as file:
        sql_script = file.read()

    cursor.executescript(sql_script)
    conn.commit()
    conn.close()


def setup_database():
    if os.path.exists(DB_NAME):
        os.remove(DB_NAME)

    run_sql_file("schemas.sql")
    run_sql_file("data.sql")

    print("Database created and sample data inserted successfully.")


def create_member():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Register New Member ---")
    member_id = int(input("Member ID: "))
    cuny_id = input("CUNY ID: ")
    email = input("Campus Email: ")
    first_name = input("First Name: ")
    last_name = input("Last Name: ")
    phone = input("Phone Number: ")
    member_type = input("Member Type (Student/Faculty/Staff): ")
    tier_id = int(input("Tier ID (1 Basic, 2 Premium, 3 Faculty/Staff): "))

    cursor.execute("""
        INSERT INTO MEMBER (
            member_id, cuny_id_number, campus_email, first_name, last_name,
            phone_number, street, city, state, zip_code,
            drivers_license_number, driver_license_expiration,
            member_type, registration_date, account_status, tier_id
        )
        VALUES (?, ?, ?, ?, ?, ?, NULL, NULL, NULL, NULL, NULL, NULL, ?, DATE('now'), 'Active', ?)
    """, (member_id, cuny_id, email, first_name, last_name, phone, member_type, tier_id))

    conn.commit()
    conn.close()

    print("New member added successfully.")


def read_available_vehicles():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Available Vehicles ---")

    cursor.execute("""
        SELECT vehicle_id, make, model, year, vehicle_type, fuel_power_type, current_mileage
        FROM VEHICLE
        WHERE vehicle_status = 'Available'
        ORDER BY vehicle_type, make;
    """)

    rows = cursor.fetchall()

    if not rows:
        print("No available vehicles found.")
    else:
        for row in rows:
            print(row)

    conn.close()

def make_reservation():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Make a Reservation ---")

    reservation_id = int(input("Reservation ID: "))
    member_id = int(input("Member ID: "))
    vehicle_id = int(input("Vehicle ID: "))
    pickup_hub_id = int(input("Pickup Hub ID: "))
    return_hub_id = int(input("Return Hub ID: "))
    requested_vehicle_type = input("Requested vehicle type (Sedan/SUV/Scooter/Bike/Cargo Van): ")
    pickup_time = input("Scheduled pickup time (YYYY-MM-DD HH:MM:SS): ")
    return_time = input("Scheduled return time (YYYY-MM-DD HH:MM:SS): ")

    cursor.execute("""
        INSERT INTO RESERVATION (
            reservation_id, member_id, vehicle_id, pickup_hub_id, return_hub_id,
            requested_vehicle_type, scheduled_pickup_time, scheduled_return_time,
            actual_pickup_time, actual_return_time, odometer_pickup, odometer_return,
            reservation_status, created_at
        )
        SELECT
            ?, ?, ?, ?, ?,
            ?, ?, ?,
            NULL, NULL, NULL, NULL,
            'Active', CURRENT_TIMESTAMP
        WHERE EXISTS (
            SELECT 1
            FROM MEMBER
            WHERE member_id = ?
              AND account_status = 'Active'
        )
        AND EXISTS (
            SELECT 1
            FROM VEHICLE
            WHERE vehicle_id = ?
              AND vehicle_status = 'Available'
        )
        AND NOT EXISTS (
            SELECT 1
            FROM RESERVATION
            WHERE vehicle_id = ?
              AND reservation_status != 'Cancelled'
              AND scheduled_pickup_time < ?
              AND scheduled_return_time > ?
        )
    """, (
        reservation_id, member_id, vehicle_id, pickup_hub_id, return_hub_id,
        requested_vehicle_type, pickup_time, return_time,
        member_id,
        vehicle_id,
        vehicle_id, return_time, pickup_time
    ))

    if cursor.rowcount == 0:
        print("Reservation could not be created. Check member status, vehicle availability, or time conflict.")
    else:
        cursor.execute("""
            UPDATE VEHICLE
            SET vehicle_status = 'Checked Out'
            WHERE vehicle_id = ?
        """, (vehicle_id,))

        conn.commit()
        print("Reservation created successfully.")

    conn.close()


def update_vehicle_status():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Update Vehicle Status ---")
    vehicle_id = int(input("Vehicle ID: "))
    new_status = input("New status (Available/Checked Out/Maintenance/Retired): ")

    cursor.execute("""
        UPDATE VEHICLE
        SET vehicle_status = ?
        WHERE vehicle_id = ?
    """, (new_status, vehicle_id))

    conn.commit()
    conn.close()

    print("Vehicle status updated successfully.")


def cancel_reservation():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Cancel Reservation ---")
    reservation_id = int(input("Reservation ID to cancel: "))

    cursor.execute("""
        UPDATE RESERVATION
        SET reservation_status = 'Cancelled'
        WHERE reservation_id = ?
    """, (reservation_id,))

    conn.commit()
    conn.close()

    print("Reservation cancelled successfully.")


def delete_incident_photo():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Delete Incident Photo ---")
    photo_id = int(input("Photo ID to delete: "))

    cursor.execute("""
        DELETE FROM INCIDENT_PHOTO
        WHERE photo_id = ?
    """, (photo_id,))

    conn.commit()
    conn.close()

    print("Incident photo deleted successfully.")


def fleet_utilization_report():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Fleet Utilization Report by Hub ---")

    cursor.execute("""
        SELECT h.hub_name,
               COUNT(vl.vehicle_id) AS total_parked,
               h.total_parking_spots,
               ROUND(COUNT(vl.vehicle_id) * 100.0 / h.total_parking_spots, 1) AS occupancy_pct
        FROM HUB h
        LEFT JOIN VEHICLE_LOCATION vl ON h.hub_id = vl.hub_id
        GROUP BY h.hub_id, h.hub_name, h.total_parking_spots
        ORDER BY h.hub_name;
    """)

    rows = cursor.fetchall()

    for row in rows:
        print(f"Hub: {row[0]} | Parked: {row[1]} | Spots: {row[2]} | Occupancy: {row[3]}%")

    conn.close()


def search_vehicles_by_type():
    conn = connect_db()
    cursor = conn.cursor()

    print("\n--- Search Vehicles by Type ---")
    vehicle_type = input("Enter type (Sedan/SUV/Scooter/Bike/Cargo Van): ")

    cursor.execute("""
        SELECT vehicle_id, make, model, vehicle_type, vehicle_status
        FROM VEHICLE
        WHERE vehicle_type = ?
        ORDER BY vehicle_status, make;
    """, (vehicle_type,))

    rows = cursor.fetchall()

    if not rows:
        print("No vehicles found.")
    else:
        for row in rows:
            print(row)

    conn.close()


def menu():
     while True:
        print("\n========== TechWheels Database App ==========")
        print("1. Setup/reset database")
        print("2. Create: Register new member")
        print("3. Read: View available vehicles")
        print("4. Create: Make reservation")
        print("5. Update: Change vehicle status")
        print("6. Delete: Cancel reservation")
        print("7. Delete: Remove incident photo")
        print("8. Report: Fleet utilization by hub")
        print("9. Advanced search: Search vehicles by type")
        print("10. Exit")

        choice = input("Choose an option: ")

        if choice == "1":
            setup_database()
        elif choice == "2":
            create_member()
        elif choice == "3":
            read_available_vehicles()
        elif choice == "4":
            make_reservation()
        elif choice == "5":
            update_vehicle_status()
        elif choice == "6":
            cancel_reservation()
        elif choice == "7":
            delete_incident_photo()
        elif choice == "8":
            fleet_utilization_report()
        elif choice == "9":
            search_vehicles_by_type()
        elif choice == "10":
            print("Goodbye.")
            break
        else:
            print("Invalid choice. Try again.")

menu()