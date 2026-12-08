# 🚀 XAMPP Setup Instructions

To run the ParkNova website on your local computer using XAMPP, follow these steps:

### 1. Copy Files

Copy the contents of the `Website` folder into a new folder named `ParkNova` inside XAMPP's `htdocs` folder:
`C:\xampp\htdocs\ParkNova\`

After copying, `index.php` should be at `C:\xampp\htdocs\ParkNova\index.php`.

### 2. Start XAMPP

Open the **XAMPP Control Panel** and Start:

- **Apache**
- **MySQL**

### 3. Create Database

The website uses the `parknova` database from the [`ParkNova-MariaDB`](ParkNova-MariaDB) folder. Its 18 tables match the schema diagram in [`EER Schema`](EER%20Schema).

Double-click `ParkNova-MariaDB/RUN_SETUP_AS_ADMIN.bat`. It creates the database with sample data and checks it.

Or, in `http://localhost/phpmyadmin/`, use the **Import** tab to import `ParkNova-MariaDB/01_parknova_schema.sql` and then `ParkNova-MariaDB/02_parknova_sample_data.sql`.

### 4. Open Application

Go to your browser and type:
`http://localhost/ParkNova/index.php`

---

### Logging In

The schema has no username, so you sign in with your **User ID or any of your mobile numbers**, plus your password. New customers can sign up on the Register page, which shows their User ID.

The sample data includes these users:

| User ID | Role | Mobile | Password |
|---|---|---|---|
| 1 | Admin | `01711000001` | `admin123` |
| 2 | Admin | `01811000002` | `admin456` |
| 3 | Customer | `01911000003` | `rahim123` |
| 4 | Customer | `01611000004` | `karim123` |
| 5 | Customer | `01311000005` | `nadia123` |
| 6 | Customer | `01411000006` | `tanvir123` |

Customer 6 owns `DHA-KA-55-5555`, which is blacklisted: booking a slot with it is refused.

Without the sample data, open `http://localhost/ParkNova/setup_users.php` once to create a first admin and customer.

### Notes for Teacher:

- Built with **PHP 8 + PDO** (Secured against SQL injection).
- Uses **Tailwind CSS** via CDN for a modern look without external CSS files.
- **MariaDB Architecture:** 18 tables normalized to 3NF, matching the schema diagram one to one, with foreign keys, triggers for the blacklist rule, and views for the derived attributes.
