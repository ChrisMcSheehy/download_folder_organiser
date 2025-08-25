# Downloads Folder Organizer

A comprehensive, enterprise-level solution to automatically organize your downloads folder with intelligent file categorization, content-specific rules, cleanup automation, and advanced scheduling.

## Features

### **Core Organization**
- **Smart File Organization**: Automatically sorts files into categorized folders
- **Content-Specific Rules**: Advanced detection for installers, portable apps, screenshots
- **Language-Specific Code Organization**: Separate folders for Python, JavaScript, Web files, etc.
- **Related Files Grouping**: Groups files with same base name together
- **Date-Based Sorting**: Chronological organization without folder clutter

### **Intelligent Automation**
- **Scheduled Execution**: Runs automatically on your preferred schedule
- **Intelligent Cleanup**: Removes old log files and compresses archives
- **Empty Folder Cleanup**: Automatically removes empty directories
- **Smart Compression**: Compresses old archives only when beneficial

### **Safety & Security**
- **File Age Protection**: Won't move files still being downloaded
- **Duplicate Handling**: Intelligent renaming instead of overwriting
- **No Executable Scanning**: Moves executables without security scanning (configurable)
- **Comprehensive Logging**: Detailed logs of all operations
- **Dry Run Mode**: Preview changes before applying

### **Advanced Features**
- **Cross-Platform**: Python and PowerShell versions available
- **Configurable Rules**: JSON-based configuration for easy customization
- **Performance Optimized**: Handles large directories efficiently
- **Backward Compatible**: All original features preserved

## Complete Organization Structure

Your downloads folder will be organized into these categories with intelligent subfolders:

### **Main Categories**
- **📁 Images**: `.jpg`, `.jpeg`, `.png`, `.gif`, `.bmp`, `.tiff`, `.webp`, `.svg`, `.ico`
  - **📁 Screenshots/**: Auto-detected screenshots
- **📁 Documents**: `.pdf`, `.md`, `.txt`, `.doc`, `.docx`, `.rtf`, `.odt`
- **📁 Archives**: `.zip`, `.rar`, `.7z`, `.tar`, `.gz`, `.bz2`, `.xz`
- **📁 Software**: `.exe`, `.msi`, `.dmg`, `.pkg`, `.deb`, `.rpm`, `.appimage`
  - **📁 Installers/**: Auto-detected installer files
  - **📁 Portable/**: Auto-detected portable applications
- **📁 Videos**: `.mp4`, `.avi`, `.mkv`, `.mov`, `.wmv`, `.flv`, `.webm`, `.m4v`
- **📁 Audio**: `.mp3`, `.wav`, `.flac`, `.aac`, `.ogg`, `.wma`, `.m4a`
- **📁 Code**: `.py`, `.js`, `.html`, `.css`, `.json`, `.xml`, `.sql`, `.bat`, `.ps1`, `.php`, `.java`, `.cpp`, `.c`, `.h`, `.rb`, `.go`, `.rs`, `.swift`, `.kt`, `.ts`, `.jsx`, `.tsx`, `.vue`, `.scss`, `.sass`, `.less`
  - **📁 Python/**: `.py` files
  - **📁 JavaScript/**: `.js`, `.ts`, `.jsx`, `.tsx` files
  - **📁 Web/**: `.html`, `.css`, `.scss`, `.sass`, `.less`, `.vue` files
  - **📁 Data/**: `.json`, `.xml` files
  - **📁 Scripts/**: `.bat`, `.ps1`, `.sh`, `.cmd` files
- **📁 Games**: `.iso`, `.rom`, `.sav`, `.dat`, `.pak`, `.wad`, `.vpk`, `.unity3d`
- **📁 Fonts**: `.ttf`, `.otf`, `.woff`, `.woff2`, `.eot`
- **📁 Temporary**: Unknown file types

### **Smart Features**
- **Screenshot Detection**: Files with "screenshot", "capture", "snip", "clip" in filename → `📁 Images/Screenshots/`
- **Installer Detection**: Files with "install", "setup", "installer" in filename → `📁 Software/Installers/`
- **Portable App Detection**: Files with "portable", "standalone", "noinst" in filename → `📁 Software/Portable/`
- **Related Files Grouping**: Files with same base name stay together in appropriate category
- **Date Sorting**: Files prefixed with date (`YYYYMMDD_filename.ext`) for chronological organization

## Setup Instructions

### Python Version (Recommended)

1. **Install Python** (if not already installed):
   - Download from [python.org](https://python.org)
   - Make sure to check "Add Python to PATH" during installation

2. **Run the organizer manually** (first time):
   ```bash
   python downloads_organizer.py
   ```

3. **Create a configuration file** (optional):
   ```bash
   python downloads_organizer.py --create-config
   ```

4. **Set up automatic scheduling**:
   ```powershell
   # Run as Administrator
   .\setup_scheduler.ps1
   ```

### PowerShell Version (Alternative)

1. **Run the organizer manually**:
   ```powershell
   .\downloads_organizer.ps1
   ```

2. **With all advanced features**:
   ```powershell
   .\downloads_organizer.ps1 -ContentSpecificRules -IntelligentCleanup -LanguageSpecificCode -DetectInstallers -DetectPortableApps
   ```

3. **Custom options**:
   ```powershell
   .\downloads_organizer.ps1 -DownloadsPath "C:\Custom\Path" -ExeRetentionDays 60 -LogRetentionDays 30
   ```

4. **Dry run to see what would happen**:
   ```powershell
   .\downloads_organizer.ps1 -DryRun
   ```

## ⚙️ Configuration Options

### **Python Version** (`organizer_config.json`)
The Python version uses a comprehensive JSON configuration file:

```json
{
  "folders": {
    "images": "📁 Images",
    "documents": "📁 Documents",
    "archives": "📁 Archives",
    "software": "📁 Software",
    "videos": "📁 Videos",
    "audio": "📁 Audio",
    "code": "📁 Code",
    "games": "📁 Games",
    "fonts": "📁 Fonts",
    "temp": "📁 Temporary"
  },
  "subfolders": {
    "screenshots": "Screenshots",
    "installers": "Installers",
    "portable": "Portable",
    "python": "Python",
    "javascript": "JavaScript",
    "web": "Web",
    "data": "Data",
    "scripts": "Scripts"
  },
  "rules": {
    "content_specific_rules": true,
    "intelligent_cleanup": true,
    "language_specific_code": true,
    "detect_installers": true,
    "detect_portable_apps": true,
    "screenshot_detection": true,
    "sort_by_date": true,
    "group_related_files": true,
    "scan_executables": false,
    "delete_old_exe_days": 30,
    "delete_empty_folders": true,
    "min_file_age_hours": 1,
    "duplicate_handling": "rename"
  },
  "cleanup_rules": {
    "log_files": {
      "retention_days": 30,
      "extensions": [".log", ".tmp", ".temp"]
    },
    "old_archives": {
      "compress_after_days": 90,
      "compression_ratio_threshold": 0.8
    }
  }
}
```

### **PowerShell Version** (Command Line Parameters)
```powershell
.\downloads_organizer.ps1 `
  -DownloadsPath "C:\Custom\Downloads" `
  -ContentSpecificRules `
  -IntelligentCleanup `
  -LanguageSpecificCode `
  -DetectInstallers `
  -DetectPortableApps `
  -ScreenshotDetection `
  -SortByDate `
  -GroupRelatedFiles `
  -ScanExecutables:$false `
  -LogRetentionDays 30 `
  -ExeRetentionDays 30 `
  -DryRun
```

## Intelligent Features

### **Content-Specific Detection**
- **Screenshot Detection**: Automatically detects files with "screenshot", "capture", "snip", "clip" patterns
- **Installer Detection**: Identifies files with "install", "setup", "installer" patterns
- **Portable App Detection**: Recognizes files with "portable", "standalone", "noinst" patterns
- **Language Detection**: Organizes code files by programming language

### **Smart Cleanup Rules**
- **Old Log File Cleanup**: Removes `.log`, `.tmp`, `.temp` files after 30 days (configurable)
- **Archive Compression**: Compresses old archives (>90 days) to save disk space
- **Empty Folder Cleanup**: Automatically removes empty directories
- **Smart Compression**: Only compresses when >20% space savings achieved

### **Advanced Organization**
- **Related Files Grouping**: Files with same base name stay together
- **Date-Based Sorting**: Adds date prefix for chronological organization
- **File Age Protection**: Won't move files still being downloaded (<1 hour old)
- **Duplicate Handling**: Intelligent renaming instead of overwriting

## Example Result Structure

```
📁 Downloads/
├── 📁 Images/
│   ├── 📁 Screenshots/
│   │   ├── 20241218_Screenshot_morning.png
│   │   └── 20241217_screen_capture.jpg
│   ├── 20241218_vacation_photo.jpg
│   └── 20241217_diagram.png
│
├── 📁 Documents/
│   ├── 20241218_report.pdf
│   ├── 20241218_report.docx  (grouped together!)
│   └── 20241217_notes.md
│
├── 📁 Code/
│   ├── 📁 Python/
│   │   └── 20241218_data_processor.py
│   ├── 📁 JavaScript/
│   │   ├── 20241218_website.js
│   │   └── 20241218_component.tsx
│   ├── 📁 Web/
│   │   ├── 20241218_website.html
│   │   ├── 20241218_website.css  (related files!)
│   │   └── 20241217_styles.scss
│   ├── 📁 Data/
│   │   ├── 20241218_config.json
│   │   └── 20241217_data.xml
│   └── 📁 Scripts/
│       ├── 20241218_deploy.bat
│       └── 20241217_backup.ps1
│
├── 📁 Software/
│   ├── 📁 Installers/
│   │   ├── 20241218_setup_program.exe
│   │   └── 20241217_installer_tool.msi
│   ├── 📁 Portable/
│   │   └── 20241218_app_portable.exe
│   └── 20241216_utility.exe
│
├── 📁 Games/
│   ├── 20241218_game.iso
│   └── 20241217_save_file.sav
│
├── 📁 Fonts/
│   ├── 20241218_custom_font.ttf
│   └── 20241217_web_font.woff2
│
├── 📁 Archives/
│   ├── 20241218_project_backup.zip.gz  (compressed!)
│   └── 20241217_documents.rar
│
├── 📁 Videos/
│   └── 20241218_tutorial.mp4
│
└── 📁 Audio/
    └── 20241218_podcast.mp3
```

## 📋 Command Line Options

### Python Version
```bash
python downloads_organizer.py --help
python downloads_organizer.py --path "C:\Custom\Downloads"
python downloads_organizer.py --config "my_config.json"
python downloads_organizer.py --dry-run
python downloads_organizer.py --create-config
```

### PowerShell Version
```powershell
Get-Help .\downloads_organizer.ps1 -Full
.\downloads_organizer.ps1 -DownloadsPath "C:\Custom\Downloads"
.\downloads_organizer.ps1 -ContentSpecificRules -IntelligentCleanup -LanguageSpecificCode
.\downloads_organizer.ps1 -DetectInstallers -DetectPortableApps -ScreenshotDetection
.\downloads_organizer.ps1 -SortByDate -GroupRelatedFiles -ScanExecutables:$false
.\downloads_organizer.ps1 -ExeRetentionDays 60 -LogRetentionDays 30
.\downloads_organizer.ps1 -DryRun
```

## Logging & Monitoring

Both versions create comprehensive logs:
- **Log file location**: `Downloads/organizer.log`
- **Log rotation**: Automatic (when file gets too large)
- **Log levels**: INFO, WARNING, ERROR, DEBUG
- **Performance Metrics**: File counts and operation times
- **Operation Tracking**: Every file move, cleanup, and compression logged
- **Error Handling**: Detailed error messages for troubleshooting
- **Dry Run Logging**: Preview mode shows what would happen without making changes

## 🔧 Scheduling Options

### Windows Task Scheduler (Automatic Setup)
```powershell
# Daily at 9 AM
.\setup_scheduler.ps1

# Weekly on Sunday
.\setup_scheduler.ps1 -Schedule "Weekly"

# Custom time
.\setup_scheduler.ps1 -Schedule "14:30"
```

### Manual Task Scheduler Setup
1. Open Task Scheduler
2. Create Basic Task
3. Set trigger (daily, weekly, etc.)
4. Set action to run: `python "C:\path\to\downloads_organizer.py"`

### Alternative Scheduling Methods
- **Windows**: Use `schtasks` command
- **Startup folder**: Add a batch file to run at startup
- **Third-party tools**: Use tools like Task Scheduler Pro

## Safety Features

- **File Age Protection**: Won't move files less than 1 hour old (prevents moving files still downloading)
- **Smart Duplicate Handling**: Renames files instead of overwriting (e.g., `file_1.txt`, `file_2.txt`)
- **No Executable Scanning**: Moves executables without security scanning (reduces security risks)
- **Comprehensive Logging**: Detailed logs for troubleshooting and audit trails
- **Dry Run Mode**: Preview all changes before applying them
- **Reversible Operations**: All file moves can be undone if needed
- **Error Recovery**: Graceful handling of permission issues and locked files
- **Backup-Friendly**: Operations are safe and don't interfere with backup systems

## Troubleshooting

### Common Issues

1. **"Python not found"**
   - Install Python from python.org
   - Make sure Python is in your PATH

2. **"Permission denied"**
   - Run as Administrator (for scheduling setup)
   - Check file permissions in Downloads folder

3. **"Files not moving"**
   - Check if files are too new (less than 1 hour old)
   - Verify Downloads folder path
   - Check log file for detailed error messages

4. **"Task not running automatically"**
   - Check Task Scheduler for the created task
   - Verify task is enabled and has correct triggers
   - Check task history for error messages

### Getting Help

- Check the log file: `Downloads/organizer.log`
- Run in dry-run mode to see what would happen
- Use verbose logging for debugging

## Performance Features

- **Batch Processing**: Handles multiple files efficiently in single operations
- **Smart Compression**: Only compresses when beneficial (>20% space savings)
- **Memory Efficient**: Handles large directories without memory issues
- **Fast File Operations**: Optimized for speed with parallel processing where possible
- **Minimal Resource Usage**: Runs efficiently in background without impacting system performance

## Performance Tips

- **Scheduling**: Run during off-peak hours to avoid interrupting downloads
- **Frequency**: Consider weekly runs instead of daily for very large download folders
- **Storage**: Use SSD storage for better performance with many small files
- **Antivirus**: Exclude organized folders from real-time scanning for better performance
- **Network**: Run when not actively downloading to avoid conflicts

## Quick Start

1. **Download all files** to a folder
2. **Run setup** (as Administrator):
   ```powershell
   .\setup_scheduler.ps1
   ```
3. **Or run manually**:
   - **Simple**: Double-click `run_organizer.bat`
   - **Python**: `python downloads_organizer.py`
   - **PowerShell**: `.\downloads_organizer.ps1`

## Key Benefits

1. **Enterprise-Level Organization**: Professional file management with intelligent categorization
2. **Time-Saving Automation**: Set it and forget it - runs automatically
3. **Space-Saving Intelligence**: Automatic compression and cleanup of old files
4. **Developer-Friendly**: Language-specific code organization and project file grouping
5. **Safety-First Design**: Protects against data loss with smart duplicate handling
6. **Highly Configurable**: Extensive customization options for any workflow
7. **Cross-Platform Support**: Works on any Windows system with Python or PowerShell
8. **Zero Maintenance**: Self-managing with automatic cleanup and error recovery

This enhanced organizer provides enterprise-level file organization with intelligent automation, comprehensive cleanup, and advanced categorization features!