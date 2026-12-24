#!/bin/bash

usage() {
    echo "Usage: $0 [-t <target directory (default: cwd)> -c <include files in current dir>]" >&2
    exit 1
}


c=false

while getopts ":t:c:" opt; do
    case "$opt" in
        t) t="$OPTARG" ;;
        c) c=true ;;
        \?) usage ;;
    esac
done

# Either for dir passed in $1 or cwd
TARGET="${t:-.}"

cd -- "$TARGET" || { echo "Error: cannot cd to '${TARGET}'" >&2; exit 1; }

shopt -s nullglob

for D in */; do
	D="${D%/}" # strip trailing slash from glob
	echo -e 'Permissions before change:'
	ls -ld "$D"
	chmod 775 "$D"
	echo -e "\nApplied chmod to dir: ${D}\nNew permissions:"
	ls -ld "$D"

	# Collect matching files, skip chmod if none found
	files=("$D"/*.mkv "$D"/*.mp4 "$D"/*.avi)
	if (( ${#files[@]} > 0 )); then
		chmod 664 "${files[@]}"
		echo -e '\nAmended files:\n--------------------'
		printf '%s\n' "${files[@]}"
	else
		echo "Files list empty for dir: ${D}"
	fi
done

if [ $c = "true" ]; then
    for file in *.{mkv,mp4,avi}; do
	    echo -e '\nAmended local files:\n--------------------'
        if [ -f "$file" ]; then
            chmod 664 "${file}"
		    printf '%s\n' "${file}"
        fi
done
fi
