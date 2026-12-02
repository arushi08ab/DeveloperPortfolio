#!/usr/bin/env bash
# Author: arushi | Roll No: 2601730222

if [ "$#" -lt 1 ]; then
    echo "Usage: ./backup.sh <folder>"
    exit 1
fi

SOURCE_FOLDER="$1"
if [ ! -d "$SOURCE_FOLDER" ]; then
    echo "Error: Folder '$SOURCE_FOLDER' does not exist."
    exit 1
fi

BACKUP_DIR="$HOME/DeveloperPortfolio_Backups"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="backup_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

if tar -czf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_FOLDER")" "$(basename "$SOURCE_FOLDER")"; then
    SIZE=$(du -h "$ARCHIVE_PATH" | awk '{print $1}')
    echo "Backup created successfully: $ARCHIVE_NAME (Size: $SIZE)"
    echo "$(date '+%Y-%m-%d %H:%M:%S') | SUCCESS | $ARCHIVE_NAME | Size: $SIZE" >> "${BACKUP_DIR}/backup.log"
else
    echo "Error: Failed to create backup for '$SOURCE_FOLDER'."
    echo "$(date '+%Y-%m-%d %H:%M:%S') | FAILED | $SOURCE_FOLDER" >> "${BACKUP_DIR}/backup.log"
    exit 1
fi
