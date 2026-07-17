#!/bin/bash
# Quick-start script: run apktool_diagnostics against a real APK

set -e

if [ $# -lt 1 ]; then
  echo "Usage: $0 <apk_file> [workdir]"
  echo "Example: $0 my-app.apk ./diagnostics_output"
  exit 1
fi

APK="$1"
WORKDIR="${2:-./work_$(date +%s)}"

echo "Running apktool_diagnostics against $APK"
echo "Workdir: $WORKDIR"

# Ensure apktool.jar is available (download if missing)
if [ ! -f apktool.jar ]; then
  echo "apktool.jar not found. Downloading v2.9.3..."
  curl -sL -o apktool.jar https://bitbucket.org/iBotPeaches/apktool/downloads/apktool_2.9.3.jar
fi

# Run the full pipeline
mkdir -p "$WORKDIR"

echo "=== Security Scan ==="
python3 apktool_diagnostics.py security-scan "$APK"

echo ""
echo "=== Round-trip Test (decode → rebuild) ==="
python3 apktool_diagnostics.py roundtrip apktool.jar "$APK" "$WORKDIR"

echo ""
echo "Done. Check $WORKDIR for intermediate files."
