#!/bin/bash

# ==============================================================================
# Deployment Automation Script
# Pulls the latest code, rebuilds, and restarts docker containers with zero downtime
# assumed if set up with a load balancer, otherwise minimal downtime.
# ==============================================================================

PROJECT_DIR="/home/ubuntu/cloud-log-monitor-deploy" # Update this line on actual EC2 server

echo "======================================"
echo "Starting Deployment Process - $(date)"
echo "======================================"

# Navigate to project directory
if [ -d "$PROJECT_DIR" ]; then
    cd "$PROJECT_DIR" || exit 1
else
    echo "[ERROR] Project directory $PROJECT_DIR not found!"
    exit 1
fi

# Pull latest code
echo "Pulling latest code from GitHub..."
git pull origin main

# Rebuild and restart containers
echo "Rebuilding and restarting Docker containers..."
docker-compose down
docker-compose up -d --build

# Run a quick health check to verify everything came up
echo "Running post-deploy health check..."
sleep 5 # Wait for services to start

APP_STATUS=$(docker inspect -f '{{.State.Running}}' log-monitor-app 2>/dev/null)
NGINX_STATUS=$(docker inspect -f '{{.State.Running}}' log-monitor-nginx 2>/dev/null)

if [ "$APP_STATUS" == "true" ] && [ "$NGINX_STATUS" == "true" ]; then
    echo "[SUCCESS] Deployment completed successfully! All services are running."
else
    echo "[CRITICAL ERROR] Deployment may have failed. Services are not running as expected."
    echo "  App running: $APP_STATUS"
    echo "  Nginx running: $NGINX_STATUS"
    exit 1
fi

echo "======================================"
