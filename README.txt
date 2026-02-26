Terminal File Browser 
====================================

Author: Ernestina Amoako Afriyie
Environment: Ubuntu Linux (Virtual Machine)
Language: Bash


Project Description

This project implements a terminal-based file browser using Bash scripting.
It allows users to navigate directories, open files, manage files and folders,
and dynamically filter and sort directory contents.


Core Features

- Arrow key navigation
- Enter to open file or directory
- Left arrow to go back
- Status bar displaying file metadata
- File size, permissions, last modified date, file type
- Search mode (/)
- Delete file with confirmation (d)
- Rename file (r)
- Create new file (n)
- Create new folder (m)
- Toggle hidden files (h)
- Sorting modes (s): alphabetical, size, time

Controls

↑ ↓        Navigate
←          Go back
Enter      Open file/folder
/          Search
d          Delete file
r          Rename file
n          New file
m          New folder
h          Toggle hidden files
s          Change sorting mode
q          Quit


How to Run

chmod +x file_browser.sh
./file_browser.sh

Design Decisions
----------------
- Modular function design for maintainability.
- Separate arrays for full file list and filtered results.
- State variables for sorting and hidden file toggle.
- Use of stat and file commands for metadata extraction.
