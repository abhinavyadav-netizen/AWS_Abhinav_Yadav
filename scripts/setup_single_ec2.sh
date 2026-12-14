#!/bin/bash
# Part 1: run BOTH apps on ONE EC2 instance (Ubuntu 24.04)
# Usage: bash setup_single_ec2.sh
# Before running, copy backend/.env (MONGO_URI, DB_NAME) to ~/backend.env on the instance
set -e

REPO_URL="https://github.com/abhinavyadav-netizen/AWS_Abhinav_Yadav.git"

# 1. Install Python, Node.js, npm and git
sudo apt-get update -y
sudo apt-get install -y python3-venv python3-pip nodejs npm git

# 2. Install pm2 (keeps both apps running in the background)
sudo npm install -g pm2

# 3. Get the code
cd ~
[ -d AWS_Abhinav_Yadav ] || git clone "$REPO_URL"
cd ~/AWS_Abhinav_Yadav

# 4. Backend: virtual env + packages + .env
cd backend
python3 -m venv venv
./venv/bin/pip install -r requirements.txt
[ -f ~/backend.env ] && cp ~/backend.env .env
pm2 start "./venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 2 app:app" --name flask-backend

# 5. Frontend: talks to the backend on the same machine
cd ../frontend
npm install
BACKEND_URL=http://localhost:5000 pm2 start server.js --name express-frontend

# 6. Start apps again after a reboot
pm2 save
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u "$USER" --hp "$HOME"
pm2 list
