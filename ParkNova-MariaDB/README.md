# ParkNova – MariaDB database (CSE370 Lab 08, Task 5)

Copy this whole folder to the laptop. Keep the files together.

| File | What it is |
|---|---|
| `RUN_SETUP_AS_ADMIN.bat` | **Double-click this.** It runs `setup_parknova.ps1` as Administrator. |
| `setup_parknova.ps1` | Finds XAMPP's MariaDB, starts it if needed, creates the `parknova` database, checks it, and exports it. |
| `01_parknova_schema.sql` | All 18 tables (normalized to 3NF) with their primary keys, foreign keys, data types, triggers and views. |
| `02_parknova_sample_data.sql` | Demo rows (users, vehicles, slots, payments, a blacklisted car, and so on). |
| `export/parknova_full_export.sql` | A full export (schema + data). The script rewrites it on every run (Task 5d). |

## On the laptop

1. Install XAMPP. It can be at `C:\xampp` or `D:\xampp`; the script searches every drive.
2. Double-click `RUN_SETUP_AS_ADMIN.bat`, then press **Yes** on the Windows prompt.
3. Wait for `DONE - database 'parknova' is ready`.
4. Open <http://localhost/phpmyadmin>. The `parknova` database is listed on the left.

If MySQL isn't running, the script starts it. To stop MySQL afterwards, use the XAMPP Control Panel.

**Options** (run from a PowerShell window in this folder):

```powershell
.\setup_parknova.ps1 -XamppPath "D:\xampp"      # XAMPP somewhere unusual
.\setup_parknova.ps1 -Password "rootpass"       # if root has a password
.\setup_parknova.ps1 -NoSampleData              # empty tables only
```

If the database already exists, the script asks you to type `YES` before re-creating it, because re-creating it deletes the old data.

## Without the script (phpMyAdmin only)

In phpMyAdmin, open the **Import** tab and choose `01_parknova_schema.sql`, then **Go**. Then import `02_parknova_sample_data.sql` the same way. (Or import `export/parknova_full_export.sql` alone.)

## How it matches the diagrams

- **18 tables**, matching the Schema Diagram's tables, columns, primary keys and foreign-key arrows one to one.
- **3NF (Task 4):** Violations was split into `violations`, `includes` and `listed`, because `slip_id → license_plate` and `blacklist_id → license_plate` were transitive dependencies.
- **Parking Slot** is the merged Session + Slot. It's a weak entity whose key is (`zone_id`, `slot_id`), and it belongs to a Parking Area.
- **Admin** and **Customer** are separate tables under **User**. Only customers own vehicles and write reviews. Only admins manage parking areas.
- **Blacklist rule:** when a violation is added to `listed` (linked to the Blacklist), a trigger sets that vehicle's `access_status` to `Blocked`. Another trigger refuses to put a blocked vehicle into any parking slot (*"Entry denied: this vehicle is blacklisted"*).
- **Derived attributes** (the dashed ovals) aren't stored. Four views calculate them: `v_slot_duration`, `v_payment_final_fee`, `v_vehicle_scores` (penalty and risk score) and `v_user_activity`.
- Multivalued attributes have their own tables: `mobile`, `suggest`, `additional_fee` and `cause`.

Demo logins in the sample data are stored as SHA-256 hashes. For example, user 1 (Admin) has the password `admin123`.
