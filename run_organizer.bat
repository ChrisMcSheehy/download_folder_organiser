@echo off
REM Simple batch file to run the downloads organizer
REM Double-click this file to organize your downloads folder

echo Starting Downloads Organizer...
echo.

REM Try to run Python version first
python --version >nul 2>&1
if %errorlevel% == 0 (
    echo Running Python version...
    python downloads_organizer.py
    if %errorlevel% == 0 (
        echo.
        echo ✅ Organization complete!
    ) else (
        echo ❌ Error occurred. Check the log file in your Downloads folder.
    )
) else (
    echo Python not found. Trying PowerShell version...
    powershell -ExecutionPolicy Bypass -File "downloads_organizer.ps1"
)

echo.
pause