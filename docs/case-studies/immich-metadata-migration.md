# Migrating Google Takeout Metadata to Image Files for Immich

## Background
Google Takeout exports your photos and videos with metadata stored in separate JSON sidecar files. To import your media into platforms like Immich, it is necessary to inject this metadata (such as timestamps, descriptions, and locations) back into the image and video files themselves.

## Objective
Automate the process of reading metadata from Google Takeout JSON sidecar files and writing it into the corresponding `.jpg` and `.mp4` files, making them ready for import into Immich or similar photo management systems.



## Tools Used
- **PowerShell**: For scripting the migration process on Windows.
- **ExifTool**: A powerful command-line utility for reading and writing metadata in image and video files.
  - **Download**: https://exiftool.org/ (Perl script with Windows executable distribution)
  - **Version Used**: ExifTool 13.35 (64-bit for Windows)
  - **Note**: The original binary is located in `immich migration/exiftool-13.35_64/` (archived, not included in public repo)

## Steps Taken

### 1. Preparation
- Downloaded all Google Photos data using Google Takeout.
- Extracted the Takeout archive, resulting in a folder structure with media files and their corresponding `.json` or `.supplemental-metadata.json` sidecar files.
- Downloaded and extracted ExifTool for Windows. Renamed `exiftool(-k).exe` to `exiftool.exe` to avoid unwanted pauses during batch processing.

### 2. Script Development
- Developed a PowerShell script to:
  - Recursively scan all folders for `.jpg` and `.mp4` files.
  - For each media file, check for the presence of a sidecar JSON file.
  - Use ExifTool to inject metadata from the JSON file into the media file.
  - Log successes and errors, and provide a summary at the end.
  - Optionally pause after each folder to help debug any issues.

### 3. Script Usage
- Placed the script (`migrate-metadata.ps1`) in the root of the Takeout folder.
- Ran the script in PowerShell:
  - The script processed each folder, updating files and reporting progress.
  - If ExifTool was not renamed, the script warned the user about possible pauses after each file.
  - Errors and skipped files were logged and summarized at the end.

### 4. Troubleshooting
- Addressed issues with ExifTool pausing by renaming the executable.
- Improved folder and file detection logic to ensure all media files were processed.
- Added folder-by-folder processing and pausing to help identify problematic files or folders.

## Outcome
- All relevant metadata was successfully migrated from JSON sidecar files into the image and video files.
- The media files are now ready for import into Immich, with correct timestamps and metadata.

## Lessons Learned
- ExifTool's default behavior (`-k` version) can interfere with automation; always use the non-pausing version for scripts.
- PowerShell's `-Include` parameter requires careful use; `-Filter` is more reliable for non-recursive file searches.
- Folder-by-folder processing with optional pauses is helpful for debugging large batch operations.

## Example Script
```powershell
# Set paths
$exiftoolPath = "W:\temp\Takeout\Google Photos\exiftool-13.35_64\exiftool.exe"
$rootPath = "W:\temp\Takeout\Google Photos"

# Process each folder
$allFolders = @(Get-Item -Path $rootPath)
$allFolders += Get-ChildItem -Path $rootPath -Recurse -Directory

foreach ($folder in $allFolders) {
    $jpgFiles = Get-ChildItem -Path $folder.FullName -Filter "*.jpg" -File
    $mp4Files = Get-ChildItem -Path $folder.FullName -Filter "*.mp4" -File
    $mediaFiles = @($jpgFiles) + @($mp4Files)
    foreach ($mediaFile in $mediaFiles) {
        $jsonSidecar = "$($mediaFile.FullName).json"
        if (-not (Test-Path $jsonSidecar)) {
            $jsonSidecar = "$($mediaFile.FullName).supplemental-metadata.json"
        }
        if (Test-Path $jsonSidecar) {
            & $exiftoolPath -overwrite_original -json="$jsonSidecar" "$($mediaFile.FullName)"
        }
    }
    # Optional: pause after each folder
    # Read-Host "Press Enter to continue to next folder..."
}
```

## References
- [ExifTool Documentation](https://exiftool.org/)
- [Immich Documentation](https://immich.app/docs/)
- [Google Takeout Help](https://takeout.google.com/)
