#!/bin/bash

# ==============================================================================
# System Health Check Script
# This script monitors CPU, Memory, Disk space, and Docker container status.
# ==============================================================================

THRESHOLD_CPU=80
THRESHOLD_MEM=80
THRESHOLD_DISK=90

# We assume standard container names from docker-compose
CONTAINERS=("log-monitor-app" "log-monitor-nginx")

echo "======================================"
echo "Health Check Report - $(date)"
echo "======================================"

# 1. Check CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
echo "CPU Usage:      ${CPU_USAGE}%"
if (( $(echo "$CPU_USAGE > $THRESHOLD_CPU" | bc -l) )); then
    echo "  [WARNING] CPU usage is above ${THRESHOLD_CPU}%!"
fi

# 2. Check Memory Usage
MEM_USAGE=$(free -m | awk 'NR==2{printf "%.2f", $3*100/$2 }')
echo "Memory Usage:   ${MEM_USAGE}%"
if (( $(echo "$MEM_USAGE > $THRESHOLD_MEM" | bc -l) )); then
    echo "  [WARNING] Memory usage is above ${THRESHOLD_MEM}%!"
fi

# 3. Check Disk Usage (Root partition)
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
echo "Disk Usage (/): ${DISK_USAGE}%"
if [ "$DISK_USAGE" -gt "$THRESHOLD_DISK" ]; then
    echo "  [WARNING] Root disk usage is above ${THRESHOLD_DISK}%!"
fi

# 4. Check Docker Containers
echo "--------------------------------------"
echo "Container Status:"
if ! command -v docker &> /dev/null; then
    echo "  [ERROR] Docker is not installed or not in PATH."
else
    for container in "${CONTAINERS[@]}"; do
        if [ "$(docker inspect -f '{{.State.Running}}' "$container" 2>/dev/null)" == "true" ]; then
            echo "  [OK] $container is running."
        else
            echo "  [CRITICAL] $container is NOT running!"
        fi
    done
fi

echo "======================================"
