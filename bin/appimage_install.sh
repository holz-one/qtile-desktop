#!/usr/bin/env bash
set -e

# 1. Validate input file
APPIMAGE_PATH="$1"
if [ -z "$APPIMAGE_PATH" ] || [ ! -f "$APPIMAGE_PATH" ]; then
  echo "Error: Please provide a valid path to an AppImage file."
  echo "Usage: $0 /path/to/filename.AppImage"
  exit 1
fi

# 2. Extract paths and filenames
FULL_PATH=$(readlink -f "$APPIMAGE_PATH")
DIR_NAME=$(dirname "$FULL_PATH")
FILE_NAME=$(basename "$FULL_PATH")
NAME_WITHOUT_EXT="${FILE_NAME%.*}"

TARGET_DIR="${DIR_NAME}/${NAME_WITHOUT_EXT}"
BACKUP_PATH="${FULL_PATH}.bak"

echo "==> Target Folder: $TARGET_DIR"

# 3. Extract the AppImage into the destination folder
chmod +x "$FULL_PATH"
echo "==> Extracting AppImage..."
"$FULL_PATH" --appimage-extract > /dev/null

# Clean target directory if it already exists, then move squashfs-root
rm -rf "$TARGET_DIR"
mv squashfs-root "$TARGET_DIR"

# 4. Fix SUID sandbox permissions if chrome-sandbox exists
if [ -f "${TARGET_DIR}/chrome-sandbox" ]; then
  echo "==> Setting root permissions for chrome-sandbox..."
  sudo chown root:root "${TARGET_DIR}/chrome-sandbox"
  sudo chmod 4755 "${TARGET_DIR}/chrome-sandbox"
fi

# 5. Backup the original AppImage file
mv "$FULL_PATH" "$BACKUP_PATH"
echo "==> Original file backed up to: $BACKUP_PATH"

# 6. Create the replacement shell script with the original AppImage name
cat <<EOF > "$FULL_PATH"
#!/usr/bin/env bash
exec "${TARGET_DIR}/AppRun" "\$@"
EOF

chmod +x "$FULL_PATH"

echo "==> Done! You can now launch it using your original path:"
echo "    $FULL_PATH"
