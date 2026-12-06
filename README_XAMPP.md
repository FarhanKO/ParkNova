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

1. Go to `http://localhost/phpmyadmin/`
2. Open the **SQL** tab.
3. Open `Website/database.sql`, copy the code inside, paste it into the SQL box, and click **Go**. The script creates the `parknova_db` database itself.

### 4. Create the Login Users

`database.sql` creates empty tables, so there are no users yet. Open this page once to add the default users:
`http://localhost/ParkNova/setup_users.php`

### 5. Open Application

Go to your browser and type:
`http://localhost/ParkNova/index.php`

---

### Default Login Credentials:

`setup_users.php` creates these users:

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `admin` |
| Manager | `manager` | `manager` |
| Staff | `staff` | `staff` |
| Customer | `cust` | `cust` |

### Which database?

The website uses the `parknova_db` database from `Website/database.sql` (see `Website/db.php`).

The [`ParkNova-MariaDB`](ParkNova-MariaDB) folder holds a separate database named `parknova`. It is the newer, 3NF-normalized design built from the diagrams in [`EER Schema`](EER%20Schema). Its tables differ from `parknova_db`, and **the website does not use it yet**. You can install both side by side without conflict. To set up `parknova`, see [`ParkNova-MariaDB/README.md`](ParkNova-MariaDB/README.md).

### Notes for Teacher:

- Built with **PHP 8 + PDO** (Secured against SQL injection).
- Uses **Tailwind CSS** via CDN for a modern look without external CSS files.
- **MySQL Architecture:** 13 interconnected AI-focused tables ensuring complete referential integrity.
