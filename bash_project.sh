#!/usr/bin/env bash
# Exit codes:
#   0 = ran successfully
#   2 = invalid usage / runtime error

set -u

SCRIPT_NAME="$(basename "$0")"

usage() {
  cat <<EOF
Usage:
  $SCRIPT_NAME -f <password_file> [-m <min_len>] [-n] [-s] [-u] [-l] [-o <report.txt>] [-v] [-h]

Purpose:
  Audit a password list file for weak passwords using basic policy rules.
  Input supports either:
    - one password per line
    - user:password format per line (script checks only the password portion)

Options:
  -f FILE   Input password file (required)
  -m NUM    Minimum length (default: 8)
  -n        Require at least one number [0-9]
  -s        Require at least one special character (default set: !@#\$%^&*)
  -u        Require at least one uppercase letter [A-Z]
  -l        Require at least one lowercase letter [a-z]
  -o FILE   Write results to FILE (in addition to printing)
  -v        Verbose (print a reason for each weak password)
  -h        Show help/usage

Examples:
  ./$SCRIPT_NAME -f ./passwords.txt
  ./$SCRIPT_NAME -f ./passwords.txt -m 12 -n -s -u -l
  ./$SCRIPT_NAME -f ./breach_dump.txt -n -v -o report.txt
EOF
}

INFILE=""
MINLEN=8
REQ_NUM=0
REQ_SPEC=0
REQ_UPPER=0
REQ_LOWER=0
OUTFILE=""
VERBOSE=0

while getopts ":f:m:nsulo:vh" opt; do
  case "$opt" in
    f) INFILE="$OPTARG" ;;
    m) MINLEN="$OPTARG" ;;
    n) REQ_NUM=1 ;;
    s) REQ_SPEC=1 ;;
    u) REQ_UPPER=1 ;;
    l) REQ_LOWER=1 ;;
    o) OUTFILE="$OPTARG" ;;
    v) VERBOSE=1 ;;
    h) usage; exit 0 ;;
    :)
      echo "Error: -$OPTARG requires an argument." >&2
      usage >&2
      exit 2
      ;;
    \?)
      echo "Error: Unknown option: -$OPTARG" >&2
      usage >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

if [ "$#" -gt 0 ]; then
  echo "Error: Unexpected extra arguments: $*" >&2
  usage >&2
  exit 2
fi

if [ -z "$INFILE" ]; then
  echo "Error: -f <password_file> is required." >&2
  usage >&2
  exit 2
fi
if [ ! -f "$INFILE" ]; then
  echo "Error: File not found: $INFILE" >&2
  exit 2
fi
if [ ! -r "$INFILE" ]; then
  echo "Error: File not readable: $INFILE" >&2
  exit 2
fi

if ! [[ "$MINLEN" =~ ^[0-9]+$ ]] || [ "$MINLEN" -lt 1 ]; then
  echo "Error: -m <min_len> must be a positive integer." >&2
  exit 2
fi

if [ -n "$OUTFILE" ]; then
  if ! touch "$OUTFILE" 2>/dev/null; then
    echo "Error: Cannot write to output file: $OUTFILE" >&2
    exit 2
  fi
fi

write_out() {
  printf "%s\n" "$1"
  if [ -n "$OUTFILE" ]; then
    printf "%s\n" "$1" >> "$OUTFILE"
  fi
}

if [ -n "$OUTFILE" ]; then
  {
    echo "pwcheck report"
    echo "generated: $(date)"
    echo "input: $INFILE"
    echo "policy: minlen=$MINLEN req_num=$REQ_NUM req_spec=$REQ_SPEC req_upper=$REQ_UPPER req_lower=$REQ_LOWER"
    echo "------------------------------------------------------------"
  } > "$OUTFILE"
fi

NUM_REGEX='[0-9]'
UPPER_REGEX='[A-Z]'
LOWER_REGEX='[a-z]'
SPEC_REGEX='[!@#\$%\^&\*]'

total_lines=0
checked=0
weak=0
strong=0
skipped_blank=0

write_out "Password Audit"
write_out "File   : $INFILE"
write_out "Policy : minlen=$MINLEN num=$REQ_NUM spec=$REQ_SPEC upper=$REQ_UPPER lower=$REQ_LOWER"
write_out ""
write_out "Result | Length | Entry"
write_out "------ | ------ | -----"

while IFS= read -r line || [ -n "$line" ]; do
  total_lines=$((total_lines + 1))

  if [ -z "$line" ]; then
    skipped_blank=$((skipped_blank + 1))
    continue
  fi

  if [[ "$line" =~ ^[[:space:]]*# ]]; then
    continue
  fi

  password="$line"
  if [[ "$line" == *:* ]]; then
    password="${line#*:}"
  fi

  checked=$((checked + 1))

  plen=${#password}

  is_weak=0
  reasons=()

  if [ "$plen" -lt "$MINLEN" ]; then
    is_weak=1
    reasons+=("too short (<$MINLEN)")
  fi

  if [ "$REQ_NUM" -eq 1 ] && ! [[ "$password" =~ $NUM_REGEX ]]; then
    is_weak=1
    reasons+=("missing number")
  fi
  if [ "$REQ_SPEC" -eq 1 ] && ! [[ "$password" =~ $SPEC_REGEX ]]; then
    is_weak=1
    reasons+=("missing special")
  fi
  if [ "$REQ_UPPER" -eq 1 ] && ! [[ "$password" =~ $UPPER_REGEX ]]; then
    is_weak=1
    reasons+=("missing uppercase")
  fi
  if [ "$REQ_LOWER" -eq 1 ] && ! [[ "$password" =~ $LOWER_REGEX ]]; then
    is_weak=1
    reasons+=("missing lowercase")
  fi

  if [ "$is_weak" -eq 1 ]; then
    weak=$((weak + 1))
    if [ "$VERBOSE" -eq 1 ]; then
      reason_str=""
      for r in "${reasons[@]}"; do
        if [ -z "$reason_str" ]; then
          reason_str="$r"
        else
          reason_str="$reason_str; $r"
        fi
      done
      write_out "WEAK   | $plen     | $line   -> $reason_str"
    else
      write_out "WEAK   | $plen     | $line"
    fi
  else
    strong=$((strong + 1))
    write_out "OK     | $plen     | $line"
  fi

done < "$INFILE"

write_out ""
write_out "Summary"
write_out "  Total lines read : $total_lines"
write_out "  Checked entries  : $checked"
write_out "  Strong           : $strong"
write_out "  Weak             : $weak"
write_out "  Skipped blanks   : $skipped_blank"

exit 0