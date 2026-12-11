#!/usr/bin/env bash

TESTS_COMPLETED=()
TESTS_FAILED=()
TEST=""
COMMAND=()
EXPECTED=""
RESULT=""

# Test runner function. The arrays TESTS_COMPLETED, TESTS_FAILED, COMMAND (current function and parameters to test), as well as the variables TEST and  EXPECTED should be defined and set, where applicable, for each test. Commands to set environment or test conditions should precede the function call as well and clean up commands to reset changes should come after the call. Set the RESULT variable before call for comparison only, e.g. when expecting results outside the function scope. Set EXPECTED="<EMPTY_STRING>" if an empty string output is expected.
run_test() {
  [[ -z "${TEST}" || -z "${COMMAND}" || -z "${EXPECTED}" ]] && echo "Malformed test setup: ${TEST}. Exiting" && return 1
  [[ -n "$1" ]] && echo "Test runner function. The arrays TESTS_COMPLETED, TESTS_FAILED and PARAMS, as well as the variables TEST, COMMAND and  EXPECTED should be set for each test. Commands to set environment or test conditions should precede the function call as well and clean up commands to reset changes should come after the call. Set the RESULT variable before call for comparison only, e.g. when expecting results outside the function scope. Set RESULT="<EMPTY_STRING>" if an empty string output is expected." && return 0
  
  echo -e "\033[1;93m${TEST}\033[0m"
  
  [[ -z "${RESULT}" || "${EXPECTED}" == "<EMPTY_STRING>" ]] && RESULT="$("${COMMAND[@]}" 2>&1 | tee /dev/tty | grep "${EXPECTED}")"
  [[ "${EXPECTED}" == "<EMPTY_STRING>" ]] && EXPECTED=""
  
  echo -e "\033[1;96mRESULT:\033[0m ${RESULT}"
  [[ "${RESULT}" =~ "${EXPECTED}" ]] && echo -e "\033[1;92mPASSED:\033[0m ${TEST}" && TESTS_COMPLETED+=("${TEST}") || { echo -e "\033[1;91mFAILED:\033[0m ${TEST}"; TESTS_FAILED+=("${TEST}<:>${EXPECTED}<:>${RESULT}"); }
  echo ""
}

test_enumerate() {
  [[ -z "$1" ]] && echo "Nothing to enumerate." 1>&2 && return 0
  local failures=1 OLD_IFS delim
  local fields=()
  if [[ "$1" == "-f" ]]; then
    failures=0
    [[ -z "$2" || "${#2}" -gt 5 ]] && echo "Delimiter too long or missing. 5 characters maximum." && return 1
    delim="$2"
    shift && shift
  fi
  [[ "${failures}" -eq 1 ]] && echo -e "\033[1;92m-----===== PASSED =====-----\033[0m" || echo -e "\033[1;91m-----===== FAILED =====-----\033[0m"
  for elem in "$@"
  do
    [[ "${failures}" -eq 1 ]] && echo -e "\033[1;92m${elem}\033[0m" && continue
    awk -F'<:>' '{ print "\033[1;91m"$1"\033[0m\n\033[1;91mEXPECTED>> \033[0m"$2"\n\033[1;91m     GOT>> \033[0m"$3"\n" }' <(echo "${elem}")
  done
}

test_summary() {
  echo -e "\n\n"
  test_enumerate "${TESTS_COMPLETED[@]}"
  echo ""
  test_enumerate -f '<:>' "${TESTS_FAILED[@]}"
  echo ""
  echo -e "TESTS:\n\033[1;92mPASSED: ${#TESTS_COMPLETED[@]}\033[0m\n\033[1;91mFAILED: ${#TESTS_FAILED[@]}\033[0m"
}

equals() {
  if [[ "$1" == "$2" ]]; then
    return 0
  fi
  return 1
}

contains() {
  if [[ "$1" =~ "$2 " ]]; then
    return 0
  fi
  return 1
}

assert() { # Test function requiring 3 arguments: 1. a string describing the test; 2. the expected result string or number; 3. the actual outcome of a function or other output from $(). Prints expected and result on failure, clipping both to their first 20 characters.
## Todo: make assert accept several possible results
  local DESCRIPTION=$1
  local EXPECTED=$2
  local RESULT=$3
  local EQUALS=$4
  local PASS=0
  local CHAR_LIMIT=50

  if [[ "$EQUALS" != "-c" ]]; then
    EQUALS="-e"
  fi
  if [[ ${#} -gt 4 || ${#} -lt 3 ]]; then
    echo -e "\033[1;91mThe number of arguments provided to the assert function should be 3 or 4\033[0m" >&2
    return 1
  fi
  if [[ "$EQUALS" == "-e" ]]; then
    if [[ "$RESULT" != "$EXPECTED" ]]; then
      PASS=1
    fi
  else
    if [[ ! "$RESULT" =~ "$EXPECTED" ]]; then
      PASS=1
    fi
  fi
  if [[ "$PASS" -eq 1 ]]; then
    if [[ "${#RESULT}" -gt "$CHAR_LIMIT" ]]; then
      RESULT="${RESULT:0:$CHAR_LIMIT} (...)"
    fi
    if [[ "${#EXPECTED}" -gt "$CHAR_LIMIT" ]]; then
      EXPECTED="${EXPECTED:0:$CHAR_LIMIT} (...)"
    fi
    echo -e "\033[1;91mTEST: \033[0m${DESCRIPTION}: \033[1;91mFailed\033[0m"
    echo -e "EXPECTED:\t${EXPECTED}"
    echo -e "RESULT:\t\t${RESULT}"
    return "$PASS"
  fi
  echo -e "\033[1;92mTEST: \033[0m${DESCRIPTION}: \033[1;92mPassed\033[0m"
  return "$PASS"
}

run_assert() { # Wrapper around the assert function, providing pre-test description for user input indication and/or instruction and providing a full test summary, stored in the LOGGING_STORE global variable. The LOGGING_STORE variable MUST be provided in the calling script.
  echo -e "\033[1;93m## TEST:\033[0m $1" >&2
  local RESULT=$(assert "$@")
  LOGGING_STORE="${LOGGING_STORE}\n${RESULT}"
}
