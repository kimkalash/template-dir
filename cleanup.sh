#!/usr/bin/env bash
set -euo pipefail

STRUCT_FILE="structure.txt"
declare -a areas=()

if [[ ! -f "$STRUCT_FILE" ]]; then
  echo "Error: $STRUCT_FILE not found!" >&2
  exit 1
fi

# Read through structure.txt
while IFS= read -r raw_line; do
  # Remove any trailing CR (in case of Windows line endings)
  line="${raw_line%%$'\r'}"
  # Trim leading and trailing whitespace
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  # Skip empty lines
  [[ -z "$line" ]] && continue
  # If the original raw_line starts with a non-whitespace character, it's a top-level folder
  if [[ "${raw_line:0:1}" =~ [^[:space:]] ]]; then
    areas+=("$line")
  fi
done < "$STRUCT_FILE"

if [[ ${#areas[@]} -eq 0 ]]; then
  echo "No top-level areas found in $STRUCT_FILE" >&2
  exit 1
fi

for dir in "${areas[@]}"; do
  if [[ -d "$dir" ]]; then
    echo "Deleting: $dir/"
    rm -rf -- "$dir"
  else
    echo "Skipping (not found): $dir/"
  fi
done

echo "Cleanup complete."
