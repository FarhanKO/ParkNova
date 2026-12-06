<#
.SYNOPSIS
    Creates the ParkNova MariaDB database (CSE370 Lab 08, Task 5) on XAMPP.

.DESCRIPTION
    1. Finds XAMPP's MariaDB (C:\xampp, D:\xampp, E:\xampp, ... or -XamppPath).
    2. Starts MariaDB if it is not running.
    3. Runs 01_parknova_schema.sql (drops and re-creates the `parknova` database)
       and 02_parknova_sample_data.sql (skip with -NoSampleData).
    4. Checks every table, key and the blacklist rule, then prints a summary.
    5. Saves a full export to .\export\parknova_full_export.sql (Task 5d).

.EXAMPLE
    .\setup_parknova.ps1
    .\setup_parknova.ps1 -XamppPath "E:\Xamm" -Password "mypass"
    .\setup_parknova.ps1 -NoSampleData -Force
#>
[CmdletBinding()]
param(
    [string]$XamppPath = "",
    [string]$User = "root",
    [string]$Password = "",
    [string]$DbHost = "127.0.0.1",
    [int]$Port = 3306,
    [switch]$NoSampleData,
    [switch]$Force,          # recreate without asking if `parknova` already exists
    [switch]$NoPause         # do not wait for Enter at the end
)

$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$SchemaFile = Join-Path $Here "01_parknova_schema.sql"
$SampleFile = Join-Path $Here "02_parknova_sample_data.sql"
$DbName = "parknova"

function Write-Step($msg) { Write-Host ""; Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    [OK] $msg" -ForegroundColor Green }
function Write-Bad($msg)  { Write-Host "    [!!] $msg" -ForegroundColor Red }

function Stop-Script($msg) {
    Write-Bad $msg
    if (-not $NoPause) { Read-Host "Press Enter to close" | Out-Null }
    exit 1
}

# ---------------------------------------------------------------- find MariaDB
function Find-MysqlBin {
    $candidates = @()
    if ($XamppPath) { $candidates += (Join-Path $XamppPath "mysql\bin") }
    foreach ($d in (Get-PSDrive -PSProvider FileSystem | Select-Object -ExpandProperty Root)) {
        $candidates += (Join-Path $d "xampp\mysql\bin")
        $candidates += (Join-Path $d "Xamm\mysql\bin")
    }
    $candidates += (Join-Path $Here "..\..\Xamm\mysql\bin")
    $cmd = Get-Command mysql.exe -ErrorAction SilentlyContinue
    if ($cmd) { $candidates += (Split-Path -Parent $cmd.Source) }
    $candidates += (Get-ChildItem "C:\Program Files\MariaDB*\bin" -Directory -ErrorAction SilentlyContinue |
                    Select-Object -ExpandProperty FullName)
    foreach ($c in $candidates) {
        if ($c -and (Test-Path (Join-Path $c "mysql.exe"))) { return (Resolve-Path $c).Path }
    }
    return $null
}

# Runs a native program, returns @{Code; Out; Err}. Optional file goes to stdin.
function Invoke-Native([string]$exe, [string[]]$argList, [string]$stdinFile = "") {
    $outF = [IO.Path]::GetTempFileName(); $errF = [IO.Path]::GetTempFileName()
    $quoted = $argList | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }
    $p = @{ FilePath = $exe; ArgumentList = $quoted; NoNewWindow = $true; Wait = $true; PassThru = $true
            RedirectStandardOutput = $outF; RedirectStandardError = $errF }
    if ($stdinFile) { $p.RedirectStandardInput = $stdinFile }
    $proc = Start-Process @p
    $r = @{ Code = $proc.ExitCode
            Out  = (Get-Content $outF -Raw -ErrorAction SilentlyContinue)
            Err  = (Get-Content $errF -Raw -ErrorAction SilentlyContinue) }
    Remove-Item $outF, $errF -Force -ErrorAction SilentlyContinue
    return $r
}

function Get-ConnArgs {
    $a = @("--host=$DbHost", "--port=$Port", "--user=$User", "--default-character-set=utf8mb4")
    if ($Password) { $a += "--password=$Password" }
    return $a
}

# Query -> array of rows (tab separated, no header)
function Invoke-Query([string]$sql, [switch]$AllowFail) {
    $r = Invoke-Native $script:Mysql ((Get-ConnArgs) + @("--batch", "--skip-column-names", "--execute=$sql"))
    if ($r.Code -ne 0 -and -not $AllowFail) { throw "SQL failed: $sql`n$($r.Err)" }
    if ($AllowFail) { return $r }
    if (-not $r.Out) { return ,@() }
    # leading comma keeps a 1-row result as an array (otherwise [0] would be its first character)
    return ,@($r.Out -split "`r?`n" | Where-Object { $_ -ne "" })
}

function Test-Server {
    $r = Invoke-Native $script:Mysql ((Get-ConnArgs) + @("--batch", "--skip-column-names", "--execute=SELECT VERSION()"))
    return $r
}

# ================================================================== main
Write-Host "ParkNova - MariaDB database setup" -ForegroundColor Yellow

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Write-Host "    (not running as Administrator - fine unless MariaDB must be started)" -ForegroundColor DarkYellow }

foreach ($f in @($SchemaFile, $SampleFile)) {
    if (-not (Test-Path $f)) { Stop-Script "Missing file: $f (keep all files of this folder together)" }
}

Write-Step "Looking for XAMPP / MariaDB"
$bin = Find-MysqlBin
if (-not $bin) { Stop-Script "mysql.exe not found. Install XAMPP, or run: .\setup_parknova.ps1 -XamppPath 'D:\xampp'" }
$script:Mysql = Join-Path $bin "mysql.exe"
$MysqlDump = Join-Path $bin "mysqldump.exe"
Write-Ok "Using $bin"

Write-Step "Checking that MariaDB is running on port $Port"
$t = Test-Server
if ($t.Code -ne 0 -and $t.Err -match "Access denied") {
    Stop-Script "MariaDB refused the login for '$User'. Run again with -Password 'your_root_password'."
}
if ($t.Code -ne 0) {
    $mysqld = Join-Path $bin "mysqld.exe"
    $ini = Join-Path $bin "my.ini"
    if (-not (Test-Path $mysqld)) { Stop-Script "MariaDB is not running and mysqld.exe was not found. Start MySQL in the XAMPP Control Panel and run again." }
    Write-Host "    MariaDB is not running - starting it..."
    $startArgs = @("--standalone")
    if (Test-Path $ini) { $startArgs = @("--defaults-file=`"$ini`"", "--standalone") }
    Start-Process -FilePath $mysqld -ArgumentList $startArgs -WorkingDirectory (Split-Path $bin -Parent) -WindowStyle Hidden | Out-Null
    $ok = $false
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Seconds 1
        $t = Test-Server
        if ($t.Code -eq 0) { $ok = $true; break }
    }
    if (-not $ok) {
        Stop-Script ("Could not start MariaDB. Open the XAMPP Control Panel, press Start next to MySQL, then run this again.`n" +
                     "    Last error: $($t.Err)")
    }
    Write-Ok "MariaDB started (it keeps running; stop it from the XAMPP Control Panel)."
}
Write-Ok ("Connected: MariaDB/MySQL " + ($t.Out.Trim()))

Write-Step "Creating database '$DbName'"
$exists = Invoke-Query "SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = '$DbName'"
if ($exists.Count -gt 0 -and -not $Force) {
    Write-Host "    Database '$DbName' already exists. Re-creating it DELETES all its current data." -ForegroundColor DarkYellow
    $ans = Read-Host "    Type YES to re-create it"
    if ($ans -ne "YES") { Stop-Script "Cancelled - nothing was changed." }
}
$r = Invoke-Native $script:Mysql (Get-ConnArgs) $SchemaFile
if ($r.Code -ne 0) { Stop-Script "Schema script failed:`n$($r.Err)" }
Write-Ok "Tables, keys, triggers and views created (01_parknova_schema.sql)"

if (-not $NoSampleData) {
    $r = Invoke-Native $script:Mysql (Get-ConnArgs) $SampleFile
    if ($r.Code -ne 0) { Stop-Script "Sample data script failed:`n$($r.Err)" }
    Write-Ok "Sample rows inserted (02_parknova_sample_data.sql)"
}

# ---------------------------------------------------------------- verify
Write-Step "Verifying against the schema diagram"
$expected = [ordered]@{
    "user"             = "user_id,password,user_type"
    "admin"            = "user_id"
    "customer"         = "user_id"
    "mobile"           = "user_id,mobile_no"
    "vehicle_category" = "cat_id,cat_type"
    "vehicles"         = "license_plate,reg_status,access_status,vehicle_type,user_id,cat_id"
    "parking_area"     = "zone_id,zone_name,capacity,admin_id"
    "parking_slot"     = "zone_id,slot_id,floor_level,occupancy,slot_type,entry_time,exit_time,cat_id,license_plate"
    "payment"          = "slip_id,base_rate,demand_multiply,v_type_multiply,peak_hour_charge,loyalty_discount,vat,zone_id,slot_id"
    "suggest"          = "slip_id,suggestions"
    "additional_fee"   = "slip_id,extra_fee"
    "blacklist"        = "blacklist_id,date_added"
    "cause"            = "blacklist_id,reason"
    "violations"       = "violation_id,violation_type,license_plate"
    "includes"         = "violation_id,slip_id"
    "listed"           = "violation_id,blacklist_id"
    "review"           = "review_id,text,submit_date,rating_score,user_id"
    "sys_act_log"      = "log_id,actions,anomaly_flag,user_id"
}
$cols = Invoke-Query ("SELECT TABLE_NAME, GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION) FROM information_schema.COLUMNS " +
                      "WHERE TABLE_SCHEMA = '$DbName' AND TABLE_NAME NOT LIKE 'v\_%' GROUP BY TABLE_NAME")
$actual = @{}
foreach ($row in $cols) { $p = $row -split "`t"; $actual[$p[0]] = $p[1] }
$problems = 0
$rows = @()
foreach ($tname in $expected.Keys) {
    if (-not $actual.ContainsKey($tname)) { Write-Bad "Table '$tname' is missing"; $problems++; continue }
    if ($actual[$tname] -ne $expected[$tname]) {
        Write-Bad "Table '$tname' columns differ. Expected: $($expected[$tname]) / Found: $($actual[$tname])"; $problems++
    }
    $n = (Invoke-Query "SELECT COUNT(*) FROM $DbName.``$tname``")[0]
    $rows += [pscustomobject]@{ Table = $tname; Columns = ($expected[$tname] -split ",").Count; Rows = [int]$n }
}
$extra = $actual.Keys | Where-Object { -not $expected.Contains($_) }
foreach ($e in $extra) { Write-Bad "Unexpected table '$e'"; $problems++ }
$rows | Format-Table -AutoSize | Out-String | Write-Host

$fk = (Invoke-Query "SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = '$DbName'")[0]
$tr = (Invoke-Query "SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DbName'")[0]
$vw = (Invoke-Query "SELECT COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA = '$DbName'")[0]
if ([int]$fk -eq 20) { Write-Ok "20 foreign keys" } else { Write-Bad "Expected 20 foreign keys, found $fk"; $problems++ }
if ([int]$tr -eq 4)  { Write-Ok "4 blacklist triggers" } else { Write-Bad "Expected 4 triggers, found $tr"; $problems++ }
if ([int]$vw -eq 4)  { Write-Ok "4 views for derived attributes" } else { Write-Bad "Expected 4 views, found $vw"; $problems++ }

if (-not $NoSampleData) {
    $blocked = (Invoke-Query "SELECT access_status FROM $DbName.vehicles WHERE license_plate = 'DHA-KA-55-5555'")[0]
    if ($blocked -eq "Blocked") { Write-Ok "Blacklisted vehicle DHA-KA-55-5555 is Blocked" } else { Write-Bad "Blacklisted vehicle is not Blocked"; $problems++ }
    $try = Invoke-Query "UPDATE $DbName.parking_slot SET license_plate = 'DHA-KA-55-5555', occupancy = 'Occupied' WHERE zone_id = 'A' AND slot_id = 'A-04'" -AllowFail
    if ($try.Code -ne 0 -and $try.Err -match "Entry denied") { Write-Ok "Blacklist rule works: a blocked vehicle cannot get a slot" }
    else { Write-Bad "Blacklist rule did NOT stop a blocked vehicle"; $problems++ }
}

# ---------------------------------------------------------------- export (Task 5d)
Write-Step "Exporting the database (Task 5d)"
$exportDir = Join-Path $Here "export"
New-Item -ItemType Directory -Force -Path $exportDir | Out-Null
$exportFile = Join-Path $exportDir "parknova_full_export.sql"
$outF = [IO.Path]::GetTempFileName()
$dumpArgs = (Get-ConnArgs) + @("--databases", $DbName, "--routines", "--triggers", "--add-drop-database", "--result-file=$outF")
$r = Invoke-Native $MysqlDump $dumpArgs
if ($r.Code -eq 0) {
    Move-Item -Force $outF $exportFile
    Write-Ok "Saved $exportFile"
} else {
    Write-Bad "Export failed (the database itself is fine): $($r.Err)"
}

Write-Host ""
if ($problems -eq 0) {
    Write-Host "DONE - database '$DbName' is ready. Open http://localhost/phpmyadmin to see it." -ForegroundColor Green
} else {
    Write-Host "Finished with $problems problem(s) - see the [!!] lines above." -ForegroundColor Red
}
if (-not $NoPause) { Read-Host "Press Enter to close" | Out-Null }
if ($problems -eq 0) { exit 0 } else { exit 1 }
