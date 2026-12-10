#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

if (( $+functions[zpm] )); then zpm load zpm-zsh/colors; fi

: ${PR_PYTHON_SYMBOL:=''}

typeset -g pr_python=''
typeset -g _pr_python_key=''
typeset -g _pr_python_version=''

VIRTUAL_ENV_DISABLE_PROMPT=1

function _pr_python() {
  pr_python=''

  [[ -n "$VIRTUAL_ENV" ]] || return 0

  local python=${commands[python]:-$commands[python3]}
  [[ -n "$python" ]] || return 0

  # The version is looked up again only when the directory, the virtualenv or the interpreter changes.
  local key="$PWD|$VIRTUAL_ENV|$python"
  if [[ $key != "$_pr_python_key" ]]; then
    local pyver
    pyver=$(command $python --version 2>&1)
    _pr_python_version=${pyver#'Python '}
    _pr_python_key=$key
  fi

  pr_python=" %{${c[blue]}${c[bold]}%}${PR_PYTHON_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[blue]}${c[bold]}%}$_pr_python_version%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_python
add-zsh-hook precmd _pr_python
_pr_python
