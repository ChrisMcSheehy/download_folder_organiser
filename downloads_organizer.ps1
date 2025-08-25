# Downloads Organizer - PowerShell Version
# Alternative PowerShell implementation for organizing downloads folder

param(
    [string]$DownloadsPath = "$env:USERPROFILE\Downloads",
    [switch]$DryRun,
    [int]$ExeRetentionDays = 30,
    [switch]$CreateDateFolders,
    [switch]$SortByDate = $true,
    [switch]$GroupRelatedFiles = $true,
    [switch]$ScreenshotDetection = $true,
    [switch]$ScanExecutables = $false,
    [switch]$ContentSpecificRules = $true,
    [switch]$IntelligentCleanup = $true,
    [switch]$LanguageSpecificCode = $true,
    [switch]$DetectInstallers = $true,
    [switch]$DetectPortableApps = $true,
    [int]$LogRetentionDays = 30
)

# Configuration
$Folders = @{
    Images = "📁 Images"
    Documents = "📁 Documents"
    Archives = "📁 Archives"
    Software = "📁 Software"
    Videos = "📁 Videos"
    Audio = "📁 Audio"
    Code = "📁 Code"
    Games = "📁 Games"
    Fonts = "📁 Fonts"
    Temporary = "📁 Temporary"
}

$Subfolders = @{
    Screenshots = "Screenshots"   # Inside Images folder
    Installers = "Installers"    # Inside Software folder
    Portable = "Portable"        # Inside Software folder
    Python = "Python"           # Inside Code folder
    JavaScript = "JavaScript"   # Inside Code folder
    Web = "Web"                 # Inside Code folder
    Data = "Data"               # Inside Code folder
    Scripts = "Scripts"         # Inside Code folder
}

$FileTypes = @{
    Images = @(".jpg", ".jpeg", ".png", ".gif", ".bmp", ".tiff", ".webp", ".svg", ".ico")
    Documents = @(".pdf", ".md", ".txt", ".doc", ".docx", ".rtf", ".odt")
    Archives = @(".zip", ".rar", ".7z", ".tar", ".gz", ".bz2", ".xz")
    Software = @(".exe", ".msi", ".dmg", ".pkg", ".deb", ".rpm", ".appimage")
    Videos = @(".mp4", ".avi", ".mkv", ".mov", ".wmv", ".flv", ".webm", ".m4v")
    Audio = @(".mp3", ".wav", ".flac", ".aac", ".ogg", ".wma", ".m4a")
    Code = @(".py", ".js", ".html", ".css", ".json", ".xml", ".sql", ".bat", ".ps1", ".php", ".java", ".cpp", ".c", ".h", ".rb", ".go", ".rs", ".swift", ".kt", ".ts", ".jsx", ".tsx", ".vue", ".scss", ".sass", ".less")
    Games = @(".iso", ".rom", ".sav", ".dat", ".pak", ".wad", ".vpk", ".unity3d")
    Fonts = @(".ttf", ".otf", ".woff", ".woff2", ".eot")
}

$InstallerPatterns = @("install", "setup", "installer", "setup.exe", "install.exe", "installer.exe")
$PortablePatterns = @("portable", "port", "standalone", "single", "noinst", "noinstall")

# Content-specific detection patterns

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    Write-Host $logMessage
    
    # Also log to file
    $logFile = Join-Path $DownloadsPath "organizer.log"
    Add-Content -Path $logFile -Value $logMessage
}

function Get-FileCategory {
    param([string]$Extension)
    
    foreach ($category in $FileTypes.Keys) {
        if ($FileTypes[$category] -contains $Extension.ToLower()) {
            return $category
        }
    }
    return "Temporary"
}

function Test-Screenshot {
    param([string]$FileName)
    
    if (-not $ScreenshotDetection) {
        return $false
    }
    
    $filenameLower = $FileName.ToLower()
    $screenshotPatterns = @("screenshot", "screen shot", "screen_shot", "capture", "snip", "clip")
    
    foreach ($pattern in $screenshotPatterns) {
        if ($filenameLower.Contains($pattern)) {
            return $true
        }
    }
    return $false
}

function Get-RelatedFiles {
    param(
        [System.IO.FileInfo]$File,
        [System.IO.FileInfo[]]$AllFiles
    )
    
    if (-not $GroupRelatedFiles) {
        return @($File)
    }
    
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($File.Name).ToLower()
    $relatedFiles = @()
    
    foreach ($otherFile in $AllFiles) {
        $otherBaseName = [System.IO.Path]::GetFileNameWithoutExtension($otherFile.Name).ToLower()
        if ($otherBaseName -eq $baseName -and $otherFile.FullName -ne $File.FullName) {
            $relatedFiles += $otherFile
        }
    }
    
    $relatedFiles += $File  # Include the original file
    return $relatedFiles
}

function Test-Installer {
    param([string]$FileName)
    
    if (-not $DetectInstallers) {
        return $false
    }
    
    $filenameLower = $FileName.ToLower()
    foreach ($pattern in $InstallerPatterns) {
        if ($filenameLower.Contains($pattern)) {
            return $true
        }
    }
    return $false
}

function Test-PortableApp {
    param([string]$FileName)
    
    if (-not $DetectPortableApps) {
        return $false
    }
    
    $filenameLower = $FileName.ToLower()
    foreach ($pattern in $PortablePatterns) {
        if ($filenameLower.Contains($pattern)) {
            return $true
        }
    }
    return $false
}

function Get-CodeLanguageCategory {
    param([string]$Extension)
    
    if (-not $LanguageSpecificCode) {
        return "Code"
    }
    
    $ext = $Extension.ToLower()
    
    # Python files
    if ($ext -eq ".py") {
        return "Python"
    }
    
    # JavaScript/TypeScript files
    if ($ext -in @(".js", ".ts", ".jsx", ".tsx")) {
        return "JavaScript"
    }
    
    # Web files (HTML, CSS, SCSS, etc.)
    if ($ext -in @(".html", ".css", ".scss", ".sass", ".less", ".vue")) {
        return "Web"
    }
    
    # Data files (JSON, XML, etc.)
    if ($ext -in @(".json", ".xml")) {
        return "Data"
    }
    
    # Script files (batch, shell, etc.)
    if ($ext -in @(".bat", ".ps1", ".sh", ".cmd")) {
        return "Scripts"
    }
    
    # Default to general code folder
    return "Code"
}

function Test-FileAge {
    param([System.IO.FileInfo]$File, [int]$MinHours = 1)
    
    $fileAge = (Get-Date) - $File.LastWriteTime
    return $fileAge.TotalHours -gt $MinHours
}

function New-OrganizedFolders {
    Write-Log "Creating organization folders..."
    
    foreach ($folderName in $Folders.Values) {
        $folderPath = Join-Path $DownloadsPath $folderName
        if (-not (Test-Path $folderPath)) {
            if (-not $DryRun) {
                New-Item -Path $folderPath -ItemType Directory -Force | Out-Null
            }
            Write-Log "Created folder: $folderName"
        }
        
        # Create subfolders based on configuration
        if ($ContentSpecificRules) {
            # Screenshots subfolder inside Images folder
            if ($folderName -eq $Folders.Images -and $ScreenshotDetection) {
                $screenshotsPath = Join-Path $folderPath $Subfolders.Screenshots
                if (-not (Test-Path $screenshotsPath)) {
                    if (-not $DryRun) {
                        New-Item -Path $screenshotsPath -ItemType Directory -Force | Out-Null
                    }
                    Write-Log "Created Screenshots subfolder: $($Subfolders.Screenshots)"
                }
            }
            
            # Software subfolders
            if ($folderName -eq $Folders.Software) {
                if ($DetectInstallers) {
                    $installersPath = Join-Path $folderPath $Subfolders.Installers
                    if (-not (Test-Path $installersPath)) {
                        if (-not $DryRun) {
                            New-Item -Path $installersPath -ItemType Directory -Force | Out-Null
                        }
                        Write-Log "Created Installers subfolder: $($Subfolders.Installers)"
                    }
                }
                
                if ($DetectPortableApps) {
                    $portablePath = Join-Path $folderPath $Subfolders.Portable
                    if (-not (Test-Path $portablePath)) {
                        if (-not $DryRun) {
                            New-Item -Path $portablePath -ItemType Directory -Force | Out-Null
                        }
                        Write-Log "Created Portable subfolder: $($Subfolders.Portable)"
                    }
                }
            }
            
            # Code language subfolders
            if ($folderName -eq $Folders.Code -and $LanguageSpecificCode) {
                $codeSubfolders = @("Python", "JavaScript", "Web", "Data", "Scripts")
                foreach ($subfolder in $codeSubfolders) {
                    $subfolderPath = Join-Path $folderPath $Subfolders[$subfolder]
                    if (-not (Test-Path $subfolderPath)) {
                        if (-not $DryRun) {
                            New-Item -Path $subfolderPath -ItemType Directory -Force | Out-Null
                        }
                        Write-Log "Created Code subfolder: $($Subfolders[$subfolder])"
                    }
                }
            }
        }
    }
}

function Move-FileToCategory {
    param(
        [System.IO.FileInfo]$File,
        [string]$Category
    )
    
    if (-not (Test-FileAge -File $File)) {
        Write-Log "File too new, skipping: $($File.Name)" -Level "DEBUG"
        return $false
    }
    
    $destinationFolder = Join-Path $DownloadsPath $Folders[$Category]
    
    # Special handling for content-specific rules
    if ($ContentSpecificRules) {
        # Screenshots in Images folder
        if ($Category -eq "Images" -and (Test-Screenshot -FileName $File.Name) -and $ScreenshotDetection) {
            $destinationFolder = Join-Path $destinationFolder $Subfolders.Screenshots
            if (-not (Test-Path $destinationFolder) -and -not $DryRun) {
                New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
            }
        }
        
        # Software subfolders
        elseif ($Category -eq "Software") {
            if (Test-Installer -FileName $File.Name) {
                $destinationFolder = Join-Path $destinationFolder $Subfolders.Installers
                if (-not (Test-Path $destinationFolder) -and -not $DryRun) {
                    New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
                }
            }
            elseif (Test-PortableApp -FileName $File.Name) {
                $destinationFolder = Join-Path $destinationFolder $Subfolders.Portable
                if (-not (Test-Path $destinationFolder) -and -not $DryRun) {
                    New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
                }
            }
        }
        
        # Code language subfolders
        elseif ($Category -eq "Code" -and $LanguageSpecificCode) {
            $languageCategory = Get-CodeLanguageCategory -Extension $File.Extension
            if ($languageCategory -ne "Code") {
                $destinationFolder = Join-Path $destinationFolder $Subfolders[$languageCategory]
                if (-not (Test-Path $destinationFolder) -and -not $DryRun) {
                    New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
                }
            }
        }
    }
    
    # Create date subfolder if enabled
    if ($CreateDateFolders) {
        $dateFolder = Get-Date -Format "yyyy-MM"
        $destinationFolder = Join-Path $destinationFolder $dateFolder
        if (-not (Test-Path $destinationFolder) -and -not $DryRun) {
            New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
        }
    }
    
    # Sort by date logic - add date prefix to filename if enabled
    $finalFileName = $File.Name
    if ($SortByDate) {
        $fileDate = $File.LastWriteTime
        $datePrefix = $fileDate.ToString("yyyyMMdd_")
        if (-not $File.Name.StartsWith($datePrefix.Substring(0, 8))) {
            $finalFileName = $datePrefix + $File.Name
        }
    }
    
    $destination = Join-Path $destinationFolder $finalFileName
    
    # Handle duplicates by renaming
    $counter = 1
    while (Test-Path $destination) {
        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($finalFileName)
        $extension = [System.IO.Path]::GetExtension($finalFileName)
        $destination = Join-Path $destinationFolder "${baseName}_${counter}${extension}"
        $counter++
    }
    
    try {
        if (-not $DryRun) {
            Move-Item -Path $File.FullName -Destination $destination
        }
        Write-Log "Moved: $($File.Name) → $Category"
        return $true
    }
    catch {
        Write-Log "Error moving $($File.Name): $($_.Exception.Message)" -Level "ERROR"
        return $false
    }
}

function Remove-OldExecutables {
    if (-not $ScanExecutables) {
        Write-Log "Executable scanning disabled - skipping old executable deletion" -Level "INFO"
        return
    }
    
    Write-Log "Checking for old executable files..."
    
    $softwareFolder = Join-Path $DownloadsPath $Folders.Software
    if (-not (Test-Path $softwareFolder)) {
        return
    }
    
    $cutoffDate = (Get-Date).AddDays(-$ExeRetentionDays)
    $deletedCount = 0
    
    Get-ChildItem -Path $softwareFolder -Recurse -File | ForEach-Object {
        if ($FileTypes.Software -contains $_.Extension.ToLower() -and $_.LastWriteTime -lt $cutoffDate) {
            try {
                if (-not $DryRun) {
                    Remove-Item -Path $_.FullName -Force
                }
                Write-Log "Deleted old executable: $($_.Name)"
                $deletedCount++
            }
            catch {
                Write-Log "Error deleting $($_.Name): $($_.Exception.Message)" -Level "ERROR"
            }
        }
    }
    
    if ($deletedCount -gt 0) {
        Write-Log "Deleted $deletedCount old executable files"
    }
}

function Remove-EmptyFolders {
    Write-Log "Removing empty folders..."
    
    $deletedCount = 0
    Get-ChildItem -Path $DownloadsPath -Directory | ForEach-Object {
        if ($_.Name -notin $Folders.Values -and (Get-ChildItem -Path $_.FullName -Force | Measure-Object).Count -eq 0) {
            try {
                if (-not $DryRun) {
                    Remove-Item -Path $_.FullName -Force
                }
                Write-Log "Deleted empty folder: $($_.Name)"
                $deletedCount++
            }
            catch {
                Write-Log "Error deleting empty folder $($_.Name): $($_.Exception.Message)" -Level "ERROR"
            }
        }
    }
    
    if ($deletedCount -gt 0) {
        Write-Log "Deleted $deletedCount empty folders"
    }
}

function Remove-OldLogFiles {
    if (-not $IntelligentCleanup) {
        return
    }
    
    Write-Log "Starting intelligent cleanup of old log files..."
    
    $logExtensions = @(".log", ".tmp", ".temp")
    $cutoffDate = (Get-Date).AddDays(-$LogRetentionDays)
    $deletedCount = 0
    
    # Search in all organized folders
    foreach ($folderName in $Folders.Values) {
        $folderPath = Join-Path $DownloadsPath $folderName
        if (Test-Path $folderPath) {
            Get-ChildItem -Path $folderPath -Recurse -File | ForEach-Object {
                if ($logExtensions -contains $_.Extension.ToLower() -and $_.LastWriteTime -lt $cutoffDate) {
                    try {
                        if (-not $DryRun) {
                            Remove-Item -Path $_.FullName -Force
                        }
                        Write-Log "Deleted old log file: $($_.Name)"
                        $deletedCount++
                    }
                    catch {
                        Write-Log "Error deleting $($_.Name): $($_.Exception.Message)" -Level "ERROR"
                    }
                }
            }
        }
    }
    
    if ($deletedCount -gt 0) {
        Write-Log "Deleted $deletedCount old log/temp files"
    }
}

function Compress-OldArchives {
    if (-not $IntelligentCleanup) {
        return
    }
    
    Write-Log "Checking for old archives to compress..."
    
    $archivesFolder = Join-Path $DownloadsPath $Folders.Archives
    if (-not (Test-Path $archivesFolder)) {
        return
    }
    
    $cutoffDate = (Get-Date).AddDays(-90)  # 90 days
    $compressedCount = 0
    
    Get-ChildItem -Path $archivesFolder -Recurse -File | ForEach-Object {
        if ($_.Extension.ToLower() -in @(".zip", ".rar", ".7z") -and $_.LastWriteTime -lt $cutoffDate) {
            # Only compress if file is large enough to benefit (10MB threshold)
            if ($_.Length -gt 10MB) {
                try {
                    $compressedPath = $_.FullName + ".gz"
                    
                    # Use .NET compression
                    Add-Type -AssemblyName System.IO.Compression.FileSystem
                    $sourceStream = [System.IO.File]::OpenRead($_.FullName)
                    $compressedStream = [System.IO.File]::Create($compressedPath)
                    $gzipStream = New-Object System.IO.Compression.GzipStream($compressedStream, [System.IO.Compression.CompressionMode]::Compress)
                    
                    $sourceStream.CopyTo($gzipStream)
                    $gzipStream.Close()
                    $compressedStream.Close()
                    $sourceStream.Close()
                    
                    # Check if compression was effective
                    $originalSize = $_.Length
                    $compressedSize = (Get-Item $compressedPath).Length
                    $ratio = $compressedSize / $originalSize
                    
                    if ($ratio -lt 0.8) {  # 20% or better compression
                        if (-not $DryRun) {
                            Remove-Item -Path $_.FullName -Force  # Delete original
                        }
                        Write-Log "Compressed archive: $($_.Name) (saved $([math]::Round((1-$ratio)*100, 1))%)"
                        $compressedCount++
                    } else {
                        # Delete compressed version if not effective
                        if (-not $DryRun) {
                            Remove-Item -Path $compressedPath -Force
                        }
                    }
                }
                catch {
                    Write-Log "Error compressing $($_.Name): $($_.Exception.Message)" -Level "ERROR"
                }
            }
        }
    }
    
    if ($compressedCount -gt 0) {
        Write-Log "Compressed $compressedCount old archives"
    }
}

# Main execution
Write-Log "Starting downloads organization in: $DownloadsPath"

if ($DryRun) {
    Write-Log "DRY RUN MODE - No files will be moved" -Level "WARN"
}

if (-not (Test-Path $DownloadsPath)) {
    Write-Log "Downloads folder does not exist: $DownloadsPath" -Level "ERROR"
    exit 1
}

New-OrganizedFolders

# Get all files in downloads folder (not in subfolders)
$filesToProcess = Get-ChildItem -Path $DownloadsPath -File
$foldersToProcess = Get-ChildItem -Path $DownloadsPath -Directory | Where-Object { $_.Name -notin $Folders.Values }

$movedCount = 0

# Process files (with related file grouping)
$processedFiles = @()

foreach ($file in $filesToProcess) {
    if ($processedFiles -contains $file.FullName) {
        continue  # Skip if already processed as part of a related group
    }
    
    $category = Get-FileCategory -Extension $file.Extension
    
    # Handle related files grouping
    if ($GroupRelatedFiles) {
        $relatedFiles = Get-RelatedFiles -File $file -AllFiles $filesToProcess
        
        # Move all related files to the same category (based on the primary file)
        foreach ($relatedFile in $relatedFiles) {
            if ($processedFiles -notcontains $relatedFile.FullName) {
                # For executables, log if scanning is disabled
                if ($FileTypes.Software -contains $relatedFile.Extension.ToLower() -and -not $ScanExecutables) {
                    Write-Log "Moving executable without scanning: $($relatedFile.Name)" -Level "INFO"
                }
                
                if (Move-FileToCategory -File $relatedFile -Category $category) {
                    $movedCount++
                }
                $processedFiles += $relatedFile.FullName
            }
        }
    } else {
        # Standard single file processing
        if ($FileTypes.Software -contains $file.Extension.ToLower() -and -not $ScanExecutables) {
            Write-Log "Moving executable without scanning: $($file.Name)" -Level "INFO"
        }
        
        if (Move-FileToCategory -File $file -Category $category) {
            $movedCount++
        }
        $processedFiles += $file.FullName
    }
}

# Process folders (move to archives)
foreach ($folder in $foldersToProcess) {
    if (Test-FileAge -File $folder) {
        $destination = Join-Path (Join-Path $DownloadsPath $Folders.Archives) $folder.Name
        
        # Handle duplicates
        $counter = 1
        while (Test-Path $destination) {
            $destination = Join-Path (Join-Path $DownloadsPath $Folders.Archives) "$($folder.Name)_$counter"
            $counter++
        }
        
        try {
            if (-not $DryRun) {
                Move-Item -Path $folder.FullName -Destination $destination
            }
            Write-Log "Moved folder: $($folder.Name) → Archives"
            $movedCount++
        }
        catch {
            Write-Log "Error moving folder $($folder.Name): $($_.Exception.Message)" -Level "ERROR"
        }
    }
}

# Clean up
Remove-OldExecutables
Remove-EmptyFolders

# Intelligent cleanup
if ($IntelligentCleanup) {
    Remove-OldLogFiles
    Compress-OldArchives
}

Write-Log "Organization complete. Moved $movedCount items."
Write-Host "✅ Downloads organization complete! Moved $movedCount items." -ForegroundColor Green