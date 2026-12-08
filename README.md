# ParkNova – Smart Parking Management System

CSE370 project: a parking management system with a MariaDB/MySQL database, designed from an EER diagram and normalized to 3NF.

## Repository contents

| Folder / file | What it holds |
|---|---|
| [`EER Schema/`](EER%20Schema) | The database design: the EER diagram, the mapped schema diagram, and the project and normalization write-ups (`.docx`). |
| [`ParkNova-MariaDB/`](ParkNova-MariaDB) | The database built from that design, with SQL scripts and a one-click setup for XAMPP. |
| [`Website/`](Website) | The web application (PHP pages). It uses the `parknova` database from `ParkNova-MariaDB/`. |
| [`README_XAMPP.md`](README_XAMPP.md) | How to run the website on XAMPP. |

## EER Schema

| Folder / file | Contents |
|---|---|
| `EER Diagram/` | The EER diagram as an editable diagrams.net file (`.drawio`), plus `.png` and `.svg` exports and a link that opens it in the online viewer. |
| `Schema Diagram/` | The relational schema mapped from the EER diagram: `.drawio`, `.svg` and `.html` exports, and a viewer link. |
| `ParkNova.docx` | The project document. |
| `ParkNova - Normalization.docx` | The normalization to 3NF. |

To edit a diagram, open its `.drawio` file at [app.diagrams.net](https://app.diagrams.net) or in the diagrams.net desktop app.

## ParkNova-MariaDB

| File | Contents |
|---|---|
| `01_parknova_schema.sql` | Creates the `parknova` database: 18 tables with their primary and foreign keys, 4 triggers that enforce the blacklist rule, and 4 views for the derived attributes. |
| `02_parknova_sample_data.sql` | Demo rows to run after the schema: users, vehicles, slots, payments and a blacklisted vehicle. |
| `export/parknova_full_export.sql` | A full `mysqldump` export (schema and data) in one file. The setup script regenerates it on each run. |
| `RUN_SETUP_AS_ADMIN.bat` | Double-click this to run the setup script. |
| `setup_parknova.ps1` | Finds XAMPP's MariaDB and starts it if needed. Then it creates the database, checks every table, key and trigger, and writes the export. |

### Set up the database

1. Install [XAMPP](https://www.apachefriends.org), open the XAMPP Control Panel and start **Apache**.
2. Double-click `ParkNova-MariaDB/RUN_SETUP_AS_ADMIN.bat` and accept the Windows prompt.
3. Wait for `DONE - database 'parknova' is ready`, then open <http://localhost/phpmyadmin>.

Without the script, use phpMyAdmin's **Import** tab. Import `01_parknova_schema.sql` and then `02_parknova_sample_data.sql`, or import `export/parknova_full_export.sql` on its own.

Running the schema script drops and re-creates the `parknova` database, which deletes any data already in it. See [`ParkNova-MariaDB/README.md`](ParkNova-MariaDB/README.md) for the script's options and for how the tables map to the diagrams.
