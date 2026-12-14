#!/bin/bash
# Part 2 (frontend instance): run only the Express frontend on this EC2
# Usage: bash setup_frontend_ec2.sh <BACKEND_PRIVATE_IP>
set -e

BACKEND_IP="$1"
if [ -z "$BACKEND_IP" ]; then
  echo "Usage: bash setup_frontend_ec2.sh <BACKEND_PRIVATE_IP>"
  exit 1
fi

REPO_URL="https://github.com/abhinavyadav-netizen/AWS_Abhinav_Yadav.git"

sudo apt-get update -y
sudo apt-get install -y nodejs npm git
sudo npm install -g pm2

cd ~
[ -d AWS_Abhinav_Yadav ] || git clone "$REPO_URL"
cd ~/AWS_Abhinav_Yadav/frontend
npm install

# The frontend reaches the backend instance over the VPC private IP
BACKEND_URL="http://$BACKEND_IP:5000" pm2 start server.js --name express-frontend
pm2 save
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u "$USER" --hp "$HOME"
pm2 list
