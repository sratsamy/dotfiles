#!/bin/bash

LAYOUT=$(cat ~/.dotfiles/tmux/layouts/2x3/layout.txt)
tmux select-layout "$LAYOUT"
