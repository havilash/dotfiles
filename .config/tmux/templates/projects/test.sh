#!/bin/bash

name="$1"
path="$2"

tmux new-session -d -s "$name" -c "$path" -n 'main'
tmux new-window -d -t "$name" -n 'run' -c "$path"
tmux new-window -d -t "$name" -n 'git' -c "$path"

sleep 1
tmux send-keys -t "${name}:git" 'lazygit' C-m
tmux send-keys -t "${name}:main" 'nvim' C-m

tmux select-window -t "$name:main"
