#!/bin/bash

LAYOUT=$(cat ~/.dotfiles/tmux/layouts/7030/layout.txt)
tmux select-layout "$LAYOUT"
