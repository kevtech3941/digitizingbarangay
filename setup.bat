@echo off
title Digitizing Barangay Governance - Setup
echo ============================================
echo Digitizing Barangay Governance - Setup
echo ============================================
echo.

REM Check PHP
where php >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] PHP not found. Please install PHP 8+ and add to PATH.
    pause
    exit /b 1
)
echo [OK] PHP found: 
php -v | findstr /i "PHP"

echo.
echo [STEP 1/5] Running pending database migrations...
php "%~dp0database\run_migrations.php"
if %errorlevel% neq 0 (
    echo [ERROR] Migrations failed. Is MySQL running in XAMPP?
    pause
    exit /b 1
)

echo.
echo [STEP 2/5] Creating accounts (randomized passwords)...
php "%~dp0database\seed_rbac.php"

echo.
echo [STEP 3/5] Seeding sample data...
php "%~dp0database\seeds\seed.php"

echo.
echo [STEP 4/5] Creating upload directories...
if not exist "uploads\photos" mkdir "uploads\photos"
if not exist "uploads\documents" mkdir "uploads\documents"
if not exist "uploads\milestones" mkdir "uploads\milestones"
if not exist "storage\logs" mkdir "storage\logs"
echo [OK] Upload and storage directories ready

echo.
echo [STEP 5/5] Verifying web access...
echo [INFO] Make sure XAMPP Apache and MySQL are running!
start "" http://localhost/DigitizingBarangayGovernance/

echo.
echo ============================================
echo Setup Complete!
echo ============================================
echo.
echo Access the app at:
echo   http://localhost/DigitizingBarangayGovernance/
echo.
echo Public transparency portal (no login needed):
echo   http://localhost/DigitizingBarangayGovernance/transparency
echo.
echo Login credentials:
echo   Passwords were generated randomly and written to:
echo     storage\logs\seed_credentials.log
echo   Hand them to the account owners, then DELETE that file.
echo   Every account must change its password at first login.

pause
