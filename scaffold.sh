#!/bin/bash

input="structure.txt"

# Stack to track current folder path by indentation level
declare -a stack

while IFS= read -r line || [[ -n "$line" ]]; do
    # Skip empty lines
    [[ -z "$line" ]] && continue

    # Count leading spaces to determine depth (2 spaces per level)
    indent=$(echo "$line" | sed -E 's/^([ ]*).*/\1/' | wc -c)
    # Adjust indent count if needed (if tabs, convert or count differently)
    level=$((indent / 2))

    # Trim leading spaces to get folder name
    folder=$(echo "$line" | sed -E 's/^[ ]*//')

    # Set or replace folder name at current level in stack
    stack[$level]="$folder"

    # Remove deeper levels from stack if any
    for ((i=level+1; i<${#stack[@]}; i++)); do
        unset stack[i]
    done

    # Construct full path from stack
    path=$(IFS=/ ; echo "${stack[*]}")

    # Create the directory if not exists
    mkdir -p "$path"
    echo "Created: $path"

done < "$input"
