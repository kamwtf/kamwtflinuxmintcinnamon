# >>> darkshadow >>>
__ds_ps1() { local s=$? d='\[\e[38;5;242m\]' b='\[\e[1;38;5;253m\]' a='\[\e[38;5;250m\]' r='\[\e[0m\]'
  [ $s -ne 0 ] && a='\[\e[38;2;255;180;171m\]'
  PS1="\n${d}╭ ${b}\w${r}\n${d}╰${a}❯${r} "; }
PROMPT_COMMAND="__ds_ps1${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
# <<< darkshadow <<<
