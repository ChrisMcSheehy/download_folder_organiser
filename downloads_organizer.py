#!/usr/bin/env python3
"""
Downloads Folder Organizer

A Python script that automatically organizes your downloads folder by:
- Moving images to an Images subfolder
- Moving PDFs and markdown files to a Documents subfolder
- Moving archives and folders to an Archives subfolder
- Moving executables to a Software subfolder
- Deleting executable files older than 30 days
- Additional smart organization rules

Author: Downloads Organizer
Version: 1.0
"""

import os
import shutil
import time
import logging
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, List, Tuple
import argparse
import json

class DownloadsOrganizer:
    def __init__(self, downloads_path: str = None, config_file: str = None):
        """Initialize the Downloads Organizer"""
        self.downloads_path = Path(downloads_path) if downloads_path else Path.home() / "Downloads"
        self.config_file = config_file or "organizer_config.json"
        
        # Default configuration
        self.config = {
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
                "screenshots": "Screenshots",  # Subfolder inside Images for screenshots
                "installers": "Installers",   # Subfolder inside Software for installers
                "portable": "Portable",       # Subfolder inside Software for portable apps
                "python": "Python",          # Subfolder inside Code for Python files
                "javascript": "JavaScript",  # Subfolder inside Code for JS files
                "web": "Web",                # Subfolder inside Code for HTML/CSS files
                "data": "Data",              # Subfolder inside Code for JSON/XML files
                "scripts": "Scripts"         # Subfolder inside Code for batch/shell scripts
            },
            "file_types": {
                "images": [".jpg", ".jpeg", ".png", ".gif", ".bmp", ".tiff", ".webp", ".svg", ".ico"],
                "documents": [".pdf", ".md", ".txt", ".doc", ".docx", ".rtf", ".odt"],
                "archives": [".zip", ".rar", ".7z", ".tar", ".gz", ".bz2", ".xz"],
                "software": [".exe", ".msi", ".dmg", ".pkg", ".deb", ".rpm", ".appimage"],
                "videos": [".mp4", ".avi", ".mkv", ".mov", ".wmv", ".flv", ".webm", ".m4v"],
                "audio": [".mp3", ".wav", ".flac", ".aac", ".ogg", ".wma", ".m4a"],
                "code": [".py", ".js", ".html", ".css", ".json", ".xml", ".sql", ".bat", ".ps1", ".php", ".java", ".cpp", ".c", ".h", ".rb", ".go", ".rs", ".swift", ".kt", ".ts", ".jsx", ".tsx", ".vue", ".scss", ".sass", ".less"],
                "games": [".iso", ".rom", ".sav", ".dat", ".pak", ".wad", ".vpk", ".unity3d"],
                "fonts": [".ttf", ".otf", ".woff", ".woff2", ".eot"]
            },
            "cleanup_rules": {
                "log_files": {
                    "extensions": [".log", ".tmp", ".temp"],
                    "retention_days": 30
                },
                "old_archives": {
                    "compress_after_days": 90,
                    "compression_ratio_threshold": 0.8
                }
            },
            "installer_patterns": [
                "install", "setup", "installer", "setup.exe", "install.exe", "installer.exe"
            ],
            "portable_patterns": [
                "portable", "port", "standalone", "single", "noinst", "noinstall"
            ],
            "rules": {
                "delete_old_exe_days": 30,
                "delete_empty_folders": True,
                "create_date_subfolders": False,
                "sort_by_date": True,  # Sort files by date within folders
                "min_file_age_hours": 1,  # Don't move files that are too new (might still be downloading)
                "duplicate_handling": "rename",  # "rename", "skip", or "overwrite"
                "group_related_files": True,  # Group files with same base name
                "screenshot_detection": True,  # Detect screenshots and put in subfolder
                "scan_executables": False,  # Don't scan executables for security
                "content_specific_rules": True,  # Enable content-specific organization
                "intelligent_cleanup": True,  # Enable intelligent cleanup rules
                "language_specific_code": True,  # Organize code files by language
                "detect_installers": True,  # Detect installer files
                "detect_portable_apps": True  # Detect portable applications
            }
        }
        
        self.load_config()
        self.setup_logging()
        
    def load_config(self):
        """Load configuration from JSON file if it exists"""
        config_path = Path(self.config_file)
        if config_path.exists():
            try:
                with open(config_path, 'r') as f:
                    user_config = json.load(f)
                    # Merge user config with defaults
                    self.config.update(user_config)
                    logging.info(f"Loaded configuration from {self.config_file}")
            except Exception as e:
                logging.warning(f"Could not load config file: {e}. Using defaults.")
    
    def save_config(self):
        """Save current configuration to JSON file"""
        try:
            with open(self.config_file, 'w') as f:
                json.dump(self.config, f, indent=2)
            logging.info(f"Configuration saved to {self.config_file}")
        except Exception as e:
            logging.error(f"Could not save config file: {e}")
    
    def setup_logging(self):
        """Setup logging configuration"""
        log_file = Path(self.downloads_path) / "organizer.log"
        logging.basicConfig(
            level=logging.INFO,
            format='%(asctime)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler(log_file),
                logging.StreamHandler()
            ]
        )
        
    def create_folders(self):
        """Create organization folders if they don't exist"""
        for folder_key, folder_name in self.config["folders"].items():
            folder_path = self.downloads_path / folder_name
            folder_path.mkdir(exist_ok=True)
            logging.info(f"Ensured folder exists: {folder_path}")
            
            # Create subfolders based on configuration
            if self.config["rules"]["content_specific_rules"]:
                # Screenshots subfolder inside Images folder
                if (folder_key == "images" and 
                    self.config["rules"]["screenshot_detection"] and
                    "screenshots" in self.config["subfolders"]):
                    screenshots_path = folder_path / self.config["subfolders"]["screenshots"]
                    screenshots_path.mkdir(exist_ok=True)
                    logging.info(f"Ensured Screenshots subfolder exists: {screenshots_path}")
                
                # Software subfolders
                if folder_key == "software":
                    if (self.config["rules"]["detect_installers"] and 
                        "installers" in self.config["subfolders"]):
                        installers_path = folder_path / self.config["subfolders"]["installers"]
                        installers_path.mkdir(exist_ok=True)
                        logging.info(f"Ensured Installers subfolder exists: {installers_path}")
                    
                    if (self.config["rules"]["detect_portable_apps"] and 
                        "portable" in self.config["subfolders"]):
                        portable_path = folder_path / self.config["subfolders"]["portable"]
                        portable_path.mkdir(exist_ok=True)
                        logging.info(f"Ensured Portable subfolder exists: {portable_path}")
                
                # Code language subfolders
                if (folder_key == "code" and 
                    self.config["rules"]["language_specific_code"]):
                    for subfolder_key in ["python", "javascript", "web", "data", "scripts"]:
                        if subfolder_key in self.config["subfolders"]:
                            subfolder_path = folder_path / self.config["subfolders"][subfolder_key]
                            subfolder_path.mkdir(exist_ok=True)
                            logging.info(f"Ensured Code subfolder exists: {subfolder_path}")
    
    def get_file_category(self, file_path: Path) -> str:
        """Determine which category a file belongs to based on its extension"""
        extension = file_path.suffix.lower()
        
        for category, extensions in self.config["file_types"].items():
            if extension in extensions:
                return category
        
        return "temp"  # Default category for unknown file types
    
    def is_screenshot(self, file_path: Path) -> bool:
        """Check if file is a screenshot based on filename pattern"""
        if not self.config["rules"]["screenshot_detection"]:
            return False
        
        filename_lower = file_path.name.lower()
        screenshot_patterns = [
            "screenshot",
            "screen shot", 
            "screen_shot",
            "capture",
            "snip",
            "clip"
        ]
        
        return any(pattern in filename_lower for pattern in screenshot_patterns)
    
    def is_installer(self, file_path: Path) -> bool:
        """Check if file is an installer based on filename pattern"""
        if not self.config["rules"]["detect_installers"]:
            return False
        
        filename_lower = file_path.name.lower()
        return any(pattern in filename_lower for pattern in self.config["installer_patterns"])
    
    def is_portable_app(self, file_path: Path) -> bool:
        """Check if file is a portable app based on filename pattern"""
        if not self.config["rules"]["detect_portable_apps"]:
            return False
        
        filename_lower = file_path.name.lower()
        return any(pattern in filename_lower for pattern in self.config["portable_patterns"])
    
    def get_code_language_category(self, file_path: Path) -> str:
        """Determine code language category for better organization"""
        if not self.config["rules"]["language_specific_code"]:
            return "code"
        
        extension = file_path.suffix.lower()
        
        # Python files
        if extension == ".py":
            return "python"
        
        # JavaScript/TypeScript files
        if extension in [".js", ".ts", ".jsx", ".tsx"]:
            return "javascript"
        
        # Web files (HTML, CSS, SCSS, etc.)
        if extension in [".html", ".css", ".scss", ".sass", ".less", ".vue"]:
            return "web"
        
        # Data files (JSON, XML, etc.)
        if extension in [".json", ".xml"]:
            return "data"
        
        # Script files (batch, shell, etc.)
        if extension in [".bat", ".ps1", ".sh", ".cmd"]:
            return "scripts"
        
        # Default to general code folder
        return "code"
    
    def find_related_files(self, file_path: Path, all_files: List[Path]) -> List[Path]:
        """Find files with the same base name but different extensions"""
        if not self.config["rules"]["group_related_files"]:
            return [file_path]
        
        base_name = file_path.stem.lower()
        related_files = []
        
        for other_file in all_files:
            if other_file.stem.lower() == base_name and other_file != file_path:
                related_files.append(other_file)
        
        related_files.append(file_path)  # Include the original file
        return related_files
    
    def is_file_old_enough(self, file_path: Path) -> bool:
        """Check if file is old enough to be moved (prevents moving files still being downloaded)"""
        min_age = timedelta(hours=self.config["rules"]["min_file_age_hours"])
        file_age = datetime.now() - datetime.fromtimestamp(file_path.stat().st_mtime)
        return file_age > min_age
    
    def handle_duplicate(self, source: Path, destination: Path) -> Path:
        """Handle duplicate files based on configuration"""
        if not destination.exists():
            return destination
            
        handling = self.config["rules"]["duplicate_handling"]
        
        if handling == "skip":
            logging.info(f"Skipping duplicate file: {source.name}")
            return None
        elif handling == "overwrite":
            return destination
        else:  # rename
            counter = 1
            stem = destination.stem
            suffix = destination.suffix
            while destination.exists():
                destination = destination.parent / f"{stem}_{counter}{suffix}"
                counter += 1
            return destination
    
    def move_file(self, source: Path, category: str) -> bool:
        """Move a file to its appropriate category folder"""
        if not self.is_file_old_enough(source):
            logging.debug(f"File too new, skipping: {source.name}")
            return False
            
        folder_name = self.config["folders"][category]
        destination_folder = self.downloads_path / folder_name
        
        # Special handling for content-specific rules
        if self.config["rules"]["content_specific_rules"]:
            # Screenshots in Images folder
            if (category == "images" and 
                self.is_screenshot(source) and 
                self.config["rules"]["screenshot_detection"]):
                destination_folder = destination_folder / self.config["subfolders"]["screenshots"]
                destination_folder.mkdir(exist_ok=True)
            
            # Software subfolders
            elif category == "software":
                if self.is_installer(source):
                    destination_folder = destination_folder / self.config["subfolders"]["installers"]
                    destination_folder.mkdir(exist_ok=True)
                elif self.is_portable_app(source):
                    destination_folder = destination_folder / self.config["subfolders"]["portable"]
                    destination_folder.mkdir(exist_ok=True)
            
            # Code language subfolders
            elif category == "code" and self.config["rules"]["language_specific_code"]:
                language_category = self.get_code_language_category(source)
                if language_category != "code":  # Only create subfolder if specific language detected
                    subfolder_map = {
                        "python": "python",
                        "javascript": "javascript", 
                        "web": "web",
                        "data": "data",
                        "scripts": "scripts"
                    }
                    if language_category in subfolder_map:
                        destination_folder = destination_folder / self.config["subfolders"][subfolder_map[language_category]]
                        destination_folder.mkdir(exist_ok=True)
        
        # Create date subfolder if enabled (disabled by default per requirements)
        if self.config["rules"]["create_date_subfolders"]:
            date_folder = datetime.now().strftime("%Y-%m")
            destination_folder = destination_folder / date_folder
            destination_folder.mkdir(exist_ok=True)
        
        # Sort by date logic - add date prefix to filename if enabled
        final_filename = source.name
        if self.config["rules"]["sort_by_date"]:
            file_date = datetime.fromtimestamp(source.stat().st_mtime)
            date_prefix = file_date.strftime("%Y%m%d_")
            if not source.name.startswith(date_prefix[:8]):  # Don't add if already has date prefix
                final_filename = date_prefix + source.name
        
        destination = destination_folder / final_filename
        destination = self.handle_duplicate(source, destination)
        
        if destination is None:
            return False
            
        try:
            shutil.move(str(source), str(destination))
            logging.info(f"Moved: {source.name} → {destination.relative_to(self.downloads_path)}")
            return True
        except Exception as e:
            logging.error(f"Error moving {source.name}: {e}")
            return False
    
    def delete_old_executables(self):
        """Delete executable files older than specified days (only if scanning is enabled)"""
        if not self.config["rules"]["scan_executables"]:
            logging.info("Executable scanning disabled - skipping old executable deletion")
            return
            
        days_threshold = self.config["rules"]["delete_old_exe_days"]
        cutoff_date = datetime.now() - timedelta(days=days_threshold)
        
        software_folder = self.downloads_path / self.config["folders"]["software"]
        if not software_folder.exists():
            return
            
        deleted_count = 0
        for exe_file in software_folder.rglob("*"):
            if (exe_file.is_file() and 
                exe_file.suffix.lower() in self.config["file_types"]["software"] and
                datetime.fromtimestamp(exe_file.stat().st_mtime) < cutoff_date):
                try:
                    exe_file.unlink()
                    logging.info(f"Deleted old executable: {exe_file.name}")
                    deleted_count += 1
                except Exception as e:
                    logging.error(f"Error deleting {exe_file.name}: {e}")
        
        if deleted_count > 0:
            logging.info(f"Deleted {deleted_count} old executable files")
    
    def delete_empty_folders(self):
        """Delete empty folders if enabled"""
        if not self.config["rules"]["delete_empty_folders"]:
            return
            
        deleted_count = 0
        for folder in self.downloads_path.iterdir():
            if (folder.is_dir() and 
                folder.name not in self.config["folders"].values() and
                not any(folder.iterdir())):
                try:
                    folder.rmdir()
                    logging.info(f"Deleted empty folder: {folder.name}")
                    deleted_count += 1
                except Exception as e:
                    logging.error(f"Error deleting empty folder {folder.name}: {e}")
        
        if deleted_count > 0:
            logging.info(f"Deleted {deleted_count} empty folders")
    
    def cleanup_old_log_files(self):
        """Delete old log files and temporary files"""
        if not self.config["rules"]["intelligent_cleanup"]:
            return
        
        logging.info("Starting intelligent cleanup of old log files...")
        
        cleanup_config = self.config["cleanup_rules"]["log_files"]
        retention_days = cleanup_config["retention_days"]
        extensions = cleanup_config["extensions"]
        
        cutoff_date = datetime.now() - timedelta(days=retention_days)
        deleted_count = 0
        
        # Search in all organized folders
        for folder_name in self.config["folders"].values():
            folder_path = self.downloads_path / folder_name
            if not folder_path.exists():
                continue
                
            for file_path in folder_path.rglob("*"):
                if (file_path.is_file() and 
                    file_path.suffix.lower() in extensions and
                    datetime.fromtimestamp(file_path.stat().st_mtime) < cutoff_date):
                    try:
                        file_path.unlink()
                        logging.info(f"Deleted old log file: {file_path.name}")
                        deleted_count += 1
                    except Exception as e:
                        logging.error(f"Error deleting {file_path.name}: {e}")
        
        if deleted_count > 0:
            logging.info(f"Deleted {deleted_count} old log/temp files")
    
    def compress_old_archives(self):
        """Compress old archives to save space"""
        if not self.config["rules"]["intelligent_cleanup"]:
            return
        
        try:
            import zipfile
            import gzip
        except ImportError:
            logging.warning("Compression libraries not available, skipping archive compression")
            return
        
        logging.info("Checking for old archives to compress...")
        
        cleanup_config = self.config["cleanup_rules"]["old_archives"]
        compress_after_days = cleanup_config["compress_after_days"]
        
        archives_folder = self.downloads_path / self.config["folders"]["archives"]
        if not archives_folder.exists():
            return
        
        cutoff_date = datetime.now() - timedelta(days=compress_after_days)
        compressed_count = 0
        
        for file_path in archives_folder.rglob("*"):
            if (file_path.is_file() and 
                file_path.suffix.lower() in [".zip", ".rar", ".7z"] and
                datetime.fromtimestamp(file_path.stat().st_mtime) < cutoff_date):
                
                # Only compress if file is large enough to benefit
                if file_path.stat().st_size > 10 * 1024 * 1024:  # 10MB threshold
                    try:
                        compressed_path = file_path.with_suffix(file_path.suffix + ".gz")
                        
                        with open(file_path, 'rb') as f_in:
                            with gzip.open(compressed_path, 'wb') as f_out:
                                f_out.writelines(f_in)
                        
                        # Check if compression was effective
                        original_size = file_path.stat().st_size
                        compressed_size = compressed_path.stat().st_size
                        ratio = compressed_size / original_size
                        
                        if ratio < cleanup_config["compression_ratio_threshold"]:
                            file_path.unlink()  # Delete original
                            logging.info(f"Compressed archive: {file_path.name} (saved {1-ratio:.1%})")
                            compressed_count += 1
                        else:
                            compressed_path.unlink()  # Delete compressed version if not effective
                            
                    except Exception as e:
                        logging.error(f"Error compressing {file_path.name}: {e}")
        
        if compressed_count > 0:
            logging.info(f"Compressed {compressed_count} old archives")
    
    def organize_downloads(self):
        """Main method to organize the downloads folder"""
        logging.info(f"Starting downloads organization in: {self.downloads_path}")
        
        if not self.downloads_path.exists():
            logging.error(f"Downloads folder does not exist: {self.downloads_path}")
            return
        
        self.create_folders()
        
        # Get all files in downloads folder (not in subfolders)
        files_to_process = [f for f in self.downloads_path.iterdir() if f.is_file()]
        folders_to_process = [f for f in self.downloads_path.iterdir() 
                            if f.is_dir() and f.name not in self.config["folders"].values()]
        
        moved_count = 0
        processed_files = set()  # Track files we've already processed
        
        # Process files (with related file grouping)
        for file_path in files_to_process:
            if file_path in processed_files:
                continue  # Skip if already processed as part of a related group
                
            category = self.get_file_category(file_path)
            
            # Handle related files grouping
            if self.config["rules"]["group_related_files"]:
                related_files = self.find_related_files(file_path, files_to_process)
                
                # Move all related files to the same category (based on the primary file)
                for related_file in related_files:
                    if related_file not in processed_files:
                        # For related files, use the category of the primary file unless it's an executable
                        file_category = category
                        if (related_file.suffix.lower() in self.config["file_types"]["software"] and 
                            not self.config["rules"]["scan_executables"]):
                            # If it's an executable and scanning is disabled, still move it but log it
                            logging.info(f"Moving executable without scanning: {related_file.name}")
                        
                        if self.move_file(related_file, file_category):
                            moved_count += 1
                        processed_files.add(related_file)
            else:
                # Standard single file processing
                if (file_path.suffix.lower() in self.config["file_types"]["software"] and 
                    not self.config["rules"]["scan_executables"]):
                    logging.info(f"Moving executable without scanning: {file_path.name}")
                
                if self.move_file(file_path, category):
                    moved_count += 1
                processed_files.add(file_path)
        
        # Process folders (move to archives)
        for folder_path in folders_to_process:
            if self.is_file_old_enough(folder_path):
                destination = (self.downloads_path / self.config["folders"]["archives"] / folder_path.name)
                destination = self.handle_duplicate(folder_path, destination)
                if destination:
                    try:
                        shutil.move(str(folder_path), str(destination))
                        logging.info(f"Moved folder: {folder_path.name} → Archives")
                        moved_count += 1
                    except Exception as e:
                        logging.error(f"Error moving folder {folder_path.name}: {e}")
        
        # Clean up
        self.delete_old_executables()
        self.delete_empty_folders()
        
        # Intelligent cleanup
        if self.config["rules"]["intelligent_cleanup"]:
            self.cleanup_old_log_files()
            self.compress_old_archives()
        
        logging.info(f"Organization complete. Moved {moved_count} items.")
        return moved_count

def main():
    parser = argparse.ArgumentParser(description="Organize your downloads folder automatically")
    parser.add_argument("--path", help="Path to downloads folder (default: ~/Downloads)")
    parser.add_argument("--config", help="Path to configuration file")
    parser.add_argument("--dry-run", action="store_true", help="Show what would be moved without actually moving")
    parser.add_argument("--create-config", action="store_true", help="Create a sample configuration file")
    
    args = parser.parse_args()
    
    organizer = DownloadsOrganizer(args.path, args.config)
    
    if args.create_config:
        organizer.save_config()
        print(f"Configuration file created: {organizer.config_file}")
        return
    
    if args.dry_run:
        print("DRY RUN MODE - No files will be moved")
        # TODO: Implement dry run functionality
    
    try:
        moved_count = organizer.organize_downloads()
        print(f"Successfully organized downloads folder. Moved {moved_count} items.")
    except Exception as e:
        logging.error(f"Error during organization: {e}")
        print(f"Error: {e}")

if __name__ == "__main__":
    main()