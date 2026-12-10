#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

local bin="$(mktemp -d)"
trap 'command rm -rf "$bin"' EXIT
print -r -- '#!/bin/sh
echo "Python 3.12.1"' >| "$bin/python"
chmod +x "$bin/python"
path=( "$bin" $path )
rehash

VIRTUAL_ENV="$bin/venv"
load_plugin pr-python

run_hooks
assert_match '3\.12\.1$' "$(plain "$pr_python")" 'shows the version inside a virtualenv'

PR_PYTHON_SYMBOL=X
run_hooks
assert_match 'X 3\.12\.1$' "$(plain "$pr_python")" 'PR_PYTHON_SYMBOL set after load is used'

PR_PYTHON_SYMBOL='%'
run_hooks
assert_match '%' "$(plain "$pr_python")" 'a literal % in the symbol is shown'
assert_eq 0 "$(plain "$pr_python" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_PYTHON_SYMBOL=X

unset VIRTUAL_ENV
run_hooks
assert_eq '' "$pr_python" 'empty outside a virtualenv'

harness_finish
