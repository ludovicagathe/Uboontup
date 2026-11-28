#!/usr/bin/env bash
#set -x
[[ -z "$SCRIPT_DIR" ]] && [[ "$(dirname "$0")" =~ ^.*/unit_tests$ || "$(realpath "$(dirname "$0")")" =~ ^.*/unit_tests$ ]] && SCRIPT_DIR="$(realpath $(dirname "$0")/../..)" || { [[ -d "$HOME/repos/uboontup" ]] && SCRIPT_DIR="$HOME/repos/uboontup"; } || { [[ -d "$HOME/repos/Uboontup" ]] && SCRIPT_DIR="$HOME/repos/Uboontup"; } || { echo "Script parent could not be determined. Exiting."; exit 1; }
source "$SCRIPT_DIR/lib/messages.sh"
[[ -n $RED ]] || define_font_colours

empty_dir() {
  local directory real_path ls_output scan_result
  local empty=0
  
  [[ "$#" -eq 0 ]] && echo "File or directory argument missing. Exiting." 1>&2 && return 1
  
  for directory in "$@"
  do
    real_path="$(realpath ${directory})"
    [[ "$?" -gt 0 ]] && echo "The file or directory provided does not exist" 1>&2 && return 1
    [[ ! -d  "${real_path}" ]] && echo "Argument '${directory}' provided is not a regular directory. Exiting." 1>&2 && return 1
    ls_output="$(ls -A ${real_path})"
    scan_result="$?"
    [[ "${scan_result}" -gt 0 ]] && echo "Error on accessing '${directory}'. Treating as empty." 1>&2 && empty=1 && break
    [[ -z "${ls_output}" ]] && empty=1 && break
  done
  
  [[ "${empty}" -eq 1 ]] && return 2
  
  return 0
}

#empty_dir "test" "." "./" "../" ".." "/home/ludz" "/root"

empty_dir || [[ "$?" -eq 1 ]] && gecho "PASSED: Errors on no arguments" || recho "FAILED: : Errors on no arguments"
empty_dir "/xyz" || [[ "$?" -eq 1 ]] && gecho "PASSED: Errors on non-existent directory" || recho "FAILED: Errors on non-existent directory"
empty_dir "/root" || [[ "$?" -gt 0 ]] && gecho "PASSED: Errors on access denied" || recho "FAILED: Errors on access denied"
empty_dir /home/ludz /home/ludz/repos /mnt/SATA_SSD_480/Docker || [[ "$?" -gt 1 ]] && gecho "PASSED: Scan recursively through list of existing directories" || recho "FAILED: Scan recursively through list of existing directories"
empty_dir /home/ludo /home/ludz/repos /mnt/SATA_SSD_480/Docker || [[ "$?" -eq 1 ]] && gecho "PASSED: Scan through list of existing directories, fails on first non-existing argument" || recho "FAILED: Scan through list of existing directories, fails on first non-existing file"
empty_dir /home/ludz /home/ludz/repos /mnt/SATA_SSD_480/Dockers || [[ "$?" -eq 1 ]] && gecho "PASSED: Scan through list of existing directories, fails on last non-existing argument" || recho "FAILED: Scan through list of existing directories, fails on last non-existing file"
empty_dir /home/ludz /home/lud0/repos /mnt/SATA_SSD_480/Docker || [[ "$?" -eq 1 ]]  && gecho "PASSED: Scan through list of existing directories, fails on middle non-existing argument" || recho "FAILED: Scan through list of existing directories, fails on middle non-existing file"
empty_dir . || [[ "$?" -eq 2 ]] && gecho "PASSED: Scans current directory '.'" || recho "FAILED:  Scans current directory '.'"
empty_dir .. || [[ "$?" -eq 2 ]] && gecho "PASSED: Scans parent directory '..'" || recho "FAILED: Scans parent directory .."
empty_dir ./ || [[ "$?" -eq 2 ]] && gecho "PASSED: Scans current directory with trailing '/'" || recho "FAILED: Scans current directory with trailing '/'"
empty_dir ../ || [[ "$?" -eq 2 ]] && gecho "PASSED: Scans parent directory with trailing '/'" || recho "FAILED: Scans parent directory with trailing '/'"
empty_dir /home/ludz; [[ "$?" -eq 0 ]] && gecho "PASSED: Non-empty directory returns code 0" || recho "FAILED: Non-empty directory returns code 0"
empty_dir ./output; [[ "$?" -eq 2 ]] && gecho "PASSED: Empty directory returns code 2" || recho "FAILED: Empty directory returns code 2"
empty_dir ./output ~/; [[ "$?" -eq 2 ]] && gecho "PASSED: First empty directory in list returns code 2" || recho "First empty directory in list returns code 2"
empty_dir /home/ludz ./H ./output; [[ "$?" -eq 2 ]] && gecho "PASSED: Last empty directory in list returns code 2" || recho "FAILED: Last empty directory in list returns code 2"
empty_dir /home/ludz /home/ludz/repos ./output H; [[ "$?" -eq 2 ]] && gecho "PASSED: Middle empty directory in list returns code 2" || recho "FAILED: Middle empty directory in list returns code 2"
