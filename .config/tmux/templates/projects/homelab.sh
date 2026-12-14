#!/bin/bash

name="$1"
path="$2"
host="home-srv01"
ssh_cmd="srv $host on && ssh -t $host"

tmux new-session -d -s "$name" -c "$path" -n 'main'
tmux new-window -d -t "$name" -n 'srv' -c "$path"
tmux new-window -d -t "$name" -n 'git' -c "$path"
tmux new-window -d -t "$name" -n 'agent' -c "$path"

tmux split-window -h -t "${name}:srv.0" -c "$path"
tmux split-window -v -t "${name}:srv.1" -c "$path"
tmux select-layout -t "${name}:srv" main-vertical

tmux set -w -t "${name}:srv" pane-border-status top
tmux set -w -t "${name}:srv" pane-border-format ' #{@title} '
tmux set -p -t "${name}:srv.0" @title 'srv'
tmux set -p -t "${name}:srv.1" @title 'logs'
tmux set -p -t "${name}:srv.2" @title 'local'

sleep 1
tmux send-keys -t "${name}:git" 'lazygit' C-m
tmux send-keys -t "${name}:main" 'nvim' C-m
tmux send-keys -t "${name}:agent" 'claude' C-m
tmux send-keys -t "${name}:srv.0" "$ssh_cmd" C-m
tmux send-keys -t "${name}:srv.1" "$ssh_cmd 'cd ~/homelab/home-srv01 && docker compose logs -f --tail 50; exec \$SHELL -l'" C-m

tmux select-pane -t "${name}:srv.0"
tmux select-window -t "$name:main"
