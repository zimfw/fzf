() {
  local -r target=${1}
  shift
  (( ${+commands[${1}]} )) || return 1
  if [[ ! ( -s ${target} && ${target} -nt ${commands[${1}]} ) ]]; then
    "${@}" >! ${target} || return 1
    zcompile -UR ${target}
  fi
  source ${target}
} ${0:h}/fzf---zsh.zsh fzf --zsh || return 1

local fd_cmd=${(k)commands[fd]-${(k)commands[fdfind]}} bat_cmd=${(k)commands[bat]-${(k)commands[batcat]}} ls_cmd
if [[ -n ${fd_cmd} ]]; then
  export FZF_DEFAULT_COMMAND="command ${fd_cmd} -L -H --no-ignore-vcs -E .git -tf"
  export FZF_CTRL_T_COMMAND="command ${fd_cmd} -L -H --no-ignore-vcs -E .git -td -tf"
  export FZF_ALT_C_COMMAND="command ${fd_cmd} -L -H --no-ignore-vcs -E .git -td"
  functions[_fzf_compgen_path]=${FZF_CTRL_T_COMMAND}' . ${1:#.}'
  functions[_fzf_compgen_dir]=${FZF_ALT_C_COMMAND}' . ${1:#.}'
fi

if (( ${+commands[eza]} )); then
  ls_cmd='eza --group-directories-first --color=always'
elif (( ${+commands[lsd]} )); then
  ls_cmd='lsd --group-directories-first --color=always'
elif \ls --version &>/dev/null; then
  # GNU
  ls_cmd='ls --group-directories-first --color=always'
else
  # Stock OpenBSD ls does not support colors at all, but colorls does.
  if [[ ${OSTYPE} == openbsd* ]]; then
    if (( ${+commands[colorls]} )); then
      ls_cmd='colorls --color=always'
    else
      ls_cmd=ls
    fi
  else
    ls_cmd='ls --color=always'
  fi
fi
if [[ -n ${bat_cmd} ]]; then
  export FZF_CTRL_T_OPTS="--bind ctrl-/:toggle-preview --preview 'if [[ -d {} ]]; then ${ls_cmd} -1F -- {}; else ${bat_cmd} --color=always --line-range :500 -- {}; fi' ${FZF_CTRL_T_OPTS}"
fi
export FZF_ALT_C_OPTS="--bind ctrl-/:toggle-preview --preview '${ls_cmd} -1F -- {}' ${FZF_ALT_C_OPTS}"
unset fd_cmd bat_cmd ls_cmd
