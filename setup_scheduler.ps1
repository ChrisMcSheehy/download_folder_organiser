# Downloads Organizer - Windows Task Scheduler Setup
# This script creates a scheduled task to run the downloads organizer automatically

param(
    [string]$ScriptPath = (Join-Path $PSScriptRoot "downloads_organizer.py"),
    [string]$Schedule = "Daily",  # Daily, Weekly, or specify time like "10:00"
    [string]$TaskName = "Downloads Organizer"
)

Write-Host "Setting up Downloads Organizer scheduled task..." -ForegroundColor Green

# Check if Python is installed
try {
    $pythonPath = (Get-Command python).Source
    Write-Host "Found Python at: $pythonPath" -ForegroundColor Green
} catch {
    Write-Host "Python not found! Please install Python first." -ForegroundColor Red
    exit 1
}

# Check if script exists
if (-not (Test-Path $ScriptPath)) {
    Write-Host "Script not found at: $ScriptPath" -ForegroundColor Red
    exit 1
}

# Remove existing task if it exists
try {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "Removed existing task if it existed." -ForegroundColor Yellow
} catch {
    # Task didn't exist, that's fine
}

# Create the scheduled task
try {
    $action = New-ScheduledTaskAction -Execute $pythonPath -Argument "`"$ScriptPath`""
    
    # Set up trigger based on schedule parameter
    switch ($Schedule.ToLower()) {
        "daily" {
            $trigger = New-ScheduledTaskTrigger -Daily -At "09:00"
            Write-Host "Task will run daily at 9:00 AM" -ForegroundColor Cyan
        }
        "weekly" {
            $trigger = New-ScheduledTaskTrigger -Weekly -WeeksInterval 1 -DaysOfWeek Sunday -At "09:00"
            Write-Host "Task will run weekly on Sunday at 9:00 AM" -ForegroundColor Cyan
        }
        default {
            # Try to parse as time
            try {
                $time = [DateTime]::Parse($Schedule)
                $trigger = New-ScheduledTaskTrigger -Daily -At $time
                Write-Host "Task will run daily at $Schedule" -ForegroundColor Cyan
            } catch {
                Write-Host "Invalid schedule format. Using default (daily at 9:00 AM)" -ForegroundColor Yellow
                $trigger = New-ScheduledTaskTrigger -Daily -At "09:00"
            }
        }
    }
    
    # Configure task settings
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
    
    # Register the task
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Description "Automatically organize downloads folder"
    
    Write-Host "✅ Scheduled task '$TaskName' created successfully!" -ForegroundColor Green
    Write-Host "You can manage it in Task Scheduler or run 'Get-ScheduledTask -TaskName `"$TaskName`"'" -ForegroundColor Cyan
    
    # Test run option
    $testRun = Read-Host "Would you like to test run the organizer now? (y/n)"
    if ($testRun.ToLower() -eq 'y') {
        Write-Host "Running downloads organizer..." -ForegroundColor Yellow
        & python $ScriptPath
    }
    
} catch {
    Write-Host "Error creating scheduled task: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nSetup complete! The downloads organizer will run automatically according to your schedule." -ForegroundColor Green