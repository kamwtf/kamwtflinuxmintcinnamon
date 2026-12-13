# >>> fetch >>>
# picture + system info when a terminal opens (remove this block to turn it off)
[[ $- == *i* && -t 1 && -z "$FETCH_SHOWN" ]] && command -v fetch >/dev/null && { export FETCH_SHOWN=1; fetch; }
# <<< fetch <<<
