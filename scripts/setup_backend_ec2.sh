#!/bin/bash
# Part 2 (backend instance): run only the Flask backend on this EC2
# Usage: bash setup_backend_ec2.sh
# Before running, copy backend/.env (MONGO_URI, DB_NAME) to ~/backend.env on the instance
set -e

REPO_URL="https://github.com/abhinavyadav-netizen/AWS_Abhinav_Yadav.git"

sudo apt-get update -y
sudo apt-get install -y python3-venv python3-pip nodejs npm git
sudo npm install -g pm2

cd ~
[ -d AWS_Abhinav_Yadav ] || git clone "$REPO_URL"
cd ~/AWS_Abhinav_Yadav/backend

python3 -m venv venv
./venv/bin/pip install -r requirements.txt
[ -f ~/backend.env ] && cp ~/backend.env .env

pm2 start "./venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 2 app:app" --name flask-backend
pm2 save
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u "$USER" --hp "$HOME"
pm2 list
