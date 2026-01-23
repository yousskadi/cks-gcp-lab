#!/bin/bash

# Define the tmux session name
SESSION_NAME="python_server"

# Check if the tmux session already exists
tmux has-session -t $SESSION_NAME 2>/dev/null

# If the session does not exist, create it
if [ $? != 0 ]; then
  echo "Starting tmux session..."
  tmux new-session -d -s $SESSION_NAME
  tmux send-keys -t $SESSION_NAME "python3 server.py" C-m
  echo "Server started in tmux session '$SESSION_NAME'."
else
  echo "Tmux session '$SESSION_NAME' is already running."
fi