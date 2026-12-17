#!/bin/bash

name="$1"
path="$2"

# Runs inside the site panes: pick a site (any Astro project), open a shell there, pick again on exit
run_site_picker() {
  local root="$1" site
  while true; do
    site=$(cd "$root" && ls -d {*,*/main}/astro.config.* 2>/dev/null | cut -d/ -f1 | sort -u | fzf --prompt='site> ')
    tmux set -p -t "$TMUX_PANE" @title "${site:-site}"
    if [[ -d "$root/$site/main" ]]; then
      (cd "$root/$site/main" && "$SHELL")
    else
      (cd "$root/$site" && "$SHELL")
    fi
  done
}
site_picker=(bash -c "$(declare -f run_site_picker); run_site_picker \"\$1\"" _ "$path")

# Use the terminal size, otherwise the splits get distorted on attach
tmux new-session -d -x - -y - -s "$name" -c "$path" -n 'main'
tmux new-window -d -t "$name" -n 'run' -c "$path/core/main"
tmux new-window -d -t "$name" -n 'agent' -c "$path"

tmux split-window -v -l 30% -t "${name}:run.0" -c "$path" "${site_picker[@]}"
tmux split-window -h -l 35% -t "${name}:run.0" -c "$path"
tmux split-window -h -t "${name}:run.2" -c "$path" "${site_picker[@]}"

tmux set -w -t "${name}:run" pane-border-status top
tmux set -w -t "${name}:run" pane-border-format ' #{@title} '
tmux set -p -t "${name}:run.0" @title 'core'
tmux set -p -t "${name}:run.1" @title 'root'
tmux select-pane -t "${name}:run.0"

sleep 1
tmux send-keys -t "${name}:main" 'nvim' C-m
tmux send-keys -t "${name}:agent" 'claude' C-m

tmux select-window -t "$name:main"
