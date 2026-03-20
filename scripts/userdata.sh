#!/bin/bash
###############################################################################
# EC2 Bootstrap — Install Docker, clone repo, launch fleetlane-lite
# Logs: /var/log/cloud-init-output.log
###############################################################################
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

echo ">>> [1/5] System update"
apt-get update -y
apt-get upgrade -y

echo ">>> [2/5] Install Docker"
apt-get install -y ca-certificates curl gnupg lsb-release

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

systemctl enable docker
systemctl start docker
usermod -aG docker ubuntu

echo ">>> [3/5] Install Git"
apt-get install -y git

echo ">>> [4/5] Clone repository"
DEPLOY_DIR="/opt/fleetlane-lite"
git clone ${github_repo} "$DEPLOY_DIR"
chown -R ubuntu:ubuntu "$DEPLOY_DIR"

echo ">>> [5/5] Launch application stack"
cd "$DEPLOY_DIR"
docker compose up -d || docker-compose up -d

echo ">>> Bootstrap complete — $(date)"
