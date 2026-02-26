#!/bin/bash



# ==========================================================
# Terminal File Browser
# Author: Ernestina Amoako Afriyie
# Description:
# A terminal-based file browser implemented in Bash.
# Features include navigation, file operations, sorting,
# search, hidden file toggle, and status display.
# ==========================================================



# ==============================
# GLOBAL VARIABLES
# ==============================

log_file="activity.log"
current_dir=$(pwd)
selected=0
all_files=()
files=()
search_mode=false
search_query=""
show_hidden=false
sort_mode="alpha"




# ==============================
# FUNCTION: Load Files
# ==============================

load_files() {

    if $show_hidden; then
        all_files=($(ls -A))
    else
        all_files=($(ls))
    fi

    case $sort_mode in
        alpha)
            all_files=($(printf "%s\n" "${all_files[@]}" | sort))
            ;;
        size)
            all_files=($(ls -S))
            ;;
        time)
            all_files=($(ls -t))
            ;;
    esac

    files=("${all_files[@]}")
    total=${#files[@]}
}

# ==============================
# FUNCTION: Draw UI
# ==============================
draw_ui() {
    clear
    echo " Terminal File Browser"
    echo "Path: $current_dir"
    echo "--------------------------------------------------------------"

    for i in "${!files[@]}"
    do
        file="${files[$i]}"

        if [ $i -eq $selected ]; then
            tput rev
        fi

        if [ -d "$file" ]; then
            echo -e "\e[34m$file\e[0m" #directories appear in blue
        elif [ -x "$file" ]; then
            echo -e "\e[32m$file\e[0m" #executable files appear in green
        elif [ -L "$file" ]; then
            echo -e "\e[36m$file\e[0m"
        else
            echo "$file"
        fi

        tput sgr0 # to reset normal formatting
    done

    show_status
}

show_status() {
    selected_file="${files[$selected]}"

    if [ -e "$selected_file" ]; then
        size=$(stat -c%s "$selected_file" 2>/dev/null)
        perms=$(stat -c%a "$selected_file" 2>/dev/null)
        modified=$(stat -c%y "$selected_file" 2>/dev/null | cut -d'.' -f1)
        filetype=$(file -b "$selected_file" 2>/dev/null)

        echo "--------------------------------------------------------------"
        echo "[$selected_file] | ${size}B | Perm:${perms} | ${modified} | ${filetype}"
        echo "Sort: $sort_mode | Hidden: $show_hidden"
        echo "Controls: ↑ ↓ | ← Back | Enter Open | d Delete | r Rename | n File | m Folder | h Hidden | s Sort | q Quit"
    fi
}
# ==============================
# FUNCTION: Hidden Toggle
# ==============================

toggle_hidden() {
    if $show_hidden; then
        show_hidden=false
    else
        show_hidden=true
    fi

    load_files
    selected=0
}

# FUNCTION: Sort

cycle_sort() {

    case $sort_mode in
        alpha)
            sort_mode="size"
            ;;
        size)
            sort_mode="time"
            ;;
        time)
            sort_mode="alpha"
            ;;
    esac

    load_files
    selected=0
}


# ==============================
# FUNCTION: Handle Input
# ==============================

handle_input() {
    read -rsn1 key

    if [[ $key == $'\x1b' ]]; then
        read -rsn2 key
        case $key in
            '[A') ((selected--)) ;;   # Up
            '[B') ((selected++)) ;;   # Down
            '[D') go_back ;;         # Left
        esac
    elif [[ $key == "" ]]; then
        open_selected
    elif [[ $key == "/" ]]; then
    search_files
    elif [[ $key == "d" ]]; then
    delete_selected
    elif [[ $key == "n" ]]; then
    create_file
    elif [[ $key == "m" ]]; then
    create_folder
    elif [[ $key == "r" ]]; then
    rename_selected
    elif [[ $key == "h" ]]; then
    toggle_hidden
    elif [[ $key == "s" ]]; then
    cycle_sort
    elif [[ $key == "q" ]]; then
        tput cnorm
        exit 0
    fi

    # Boundary protection
    if [ $selected -lt 0 ]; then
        selected=0
    fi

    if [ $selected -ge $total ]; then
        selected=$((total - 1))
    fi
}
# ==============================
# FUNCTION: Create Folder
# ==============================

create_folder() {
    clear
    echo "Enter new folder name:"
    read new_folder

    if [ -n "$new_folder" ]; then
        mkdir "$new_folder"
        load_files
    fi
    echo "$(date): Created file $new_file" >> "$log_file"
}

# ==============================
# FUNCTION: Rename
# ==============================
rename_selected() {
    selected_file="${files[$selected]}"

    clear
    echo "Rename '$selected_file' to:"
    read new_name

    if [ -n "$new_name" ]; then
        mv "$selected_file" "$new_name"
        load_files
    fi
    echo "$(date): Renamed $selected_file to $new_name" >> "$log_file"
}

# ==============================
# FUNCTION: Delete
# ==============================

delete_selected() {
    selected_file="${files[$selected]}"

    clear
    echo "Delete '$selected_file' ? (y/n)"
    read -n1 confirm

    if [[ $confirm == "y" ]]; then
        rm -rf "$selected_file"
        echo
        echo "Deleted."
        sleep 1
        load_files
    fi
    echo "$(date): Deleted $selected_file" >> "$log_file"
}

# ==============================
# FUNCTION: Create file
# ==============================

create_file() {
    clear
    echo "Enter new file name:"
    read new_file

    if [ -n "$new_file" ]; then
        touch "$new_file"
        load_files
        selected=0
    fi
}
# ==============================
# FUNCTION: Search Files
# ==============================
search_files() {
    search_mode=true
    search_query=""

    clear
    echo " Search Mode (Press Enter to apply, ESC to cancel)"
    echo -n "Search: "

    read search_query

    if [ -z "$search_query" ]; then
        files=("${all_files[@]}")
    else
        files=()
        for file in "${all_files[@]}"
        do
            if [[ "$file" == *"$search_query"* ]]; then
                files+=("$file")
            fi
        done
    fi

    selected=0
    total=${#files[@]}
    search_mode=false
}

# ==============================
# FUNCTION: Open Selected
# ==============================
open_selected() {
    chosen="${files[$selected]}"

    if [ -d "$chosen" ]; then
        cd "$chosen"
        current_dir=$(pwd)
        selected=0
        load_files
    else
        xdg-open "$chosen" >/dev/null 2>&1 &
    fi
}

# ==============================
# FUNCTION: Go Back
# ==============================
go_back() {
    cd ..
    current_dir=$(pwd)
    selected=0
    load_files
}

# ==============================
# MAIN LOOP
# ==============================

tput civis  # Hide cursor
load_files

while true
do
    draw_ui
    handle_input
done
