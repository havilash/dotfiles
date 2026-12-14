#!/bin/bash

name="$1"
path="$2"

core="$path/headless-cms-core"

tmux new-session -d -s "$name" -c "$path" -n 'main'
tmux new-window -d -t "$name" -n 'core' -c "$core"
tmux new-window -d -t "$name" -n 'run' -c "$path"
tmux new-window -d -t "$name" -n 'git' -c "$core"
tmux new-window -d -t "$name" -n 'agent' -c "$path"

tmux split-window -t "${name}:run" -c "$path"
tmux split-window -t "${name}:run" -c "$path"
tmux split-window -t "${name}:run" -c "$path"
tmux select-layout -t "${name}:run" main-vertical
tmux select-pane -t "${name}:run.0"

tmux split-window -h -t "${name}:git" -c "$path"
tmux set -w -t "${name}:git" pane-border-status top
tmux set -w -t "${name}:git" pane-border-format ' #{@title} '
tmux set -p -t "${name}:git.0" @title 'core'
tmux set -p -t "${name}:git.1" @title 'root'

sleep 1
tmux send-keys -t "${name}:git.0" 'lazygit' C-m
tmux resize-pane -Z -t "${name}:git.0"
tmux send-keys -t "${name}:main" 'nvim' C-m
tmux send-keys -t "${name}:core" 'nvim' C-m
tmux send-keys -t "${name}:agent" 'claude' C-m

tmux select-window -t "$name:main"
