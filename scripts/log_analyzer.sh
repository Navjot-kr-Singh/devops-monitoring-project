#!/bin/bash

# ==============================================================================
# Nginx Log Analyzer Script
# Parses the Nginx access logs to get quick insights.
# Usage: ./log_analyzer.sh [PATH_TO_ACCESS_LOG]
# ==============================================================================

LOG_FILE=${1:-"/var/lib/docker/volumes/cloud-basedlogmonitoringdeploymentsystem_nginx-logs/_data/access.log"}

if [ ! -f "$LOG_FILE" ]; then
    echo "[ERROR] Log file not found at $LOG_FILE"
    echo "Usage: $0 /path/to/nginx/access.log"
    exit 1
fi

echo "======================================"
echo "Log Analysis Report - $(date)"
echo "Analyzing: $LOG_FILE"
echo "======================================"

TOTAL_REQUESTS=$(wc -l < "$LOG_FILE")
echo "Total Requests: $TOTAL_REQUESTS"
echo "--------------------------------------"

echo "Top 5 Client IPs:"
awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -nr | head -n 5 | awk '{print "  " $2 " - " $1 " requests"}'
echo "--------------------------------------"

echo "Top 5 Requested Paths:"
# The standard custom log format puts request text in quotes ($7 usually if splitting by space, but log_format custom_log_format configures differently)
# Simple awk to get the GET /path HTTP/1.1 string and pull out the /path
awk -F'"' '{print $2}' "$LOG_FILE" | awk '{print $2}' | sort | uniq -c | sort -nr | head -n 5 | awk '{print "  " $2 " - " $1 " requests"}'
echo "--------------------------------------"

echo "HTTP Status Codes Summary:"
# Extract status code. Our custom log format is: IP - User [time] "GET / HTTP/v" STATUS_CODE
awk '{print $9}' "$LOG_FILE" | sort | uniq -c | sort -nr | awk '{print "  " $2 " - " $1 " count"}'
echo "--------------------------------------"

echo "Server 5xx Errors (if any):"
awk '{if ($9 >= 500 && $9 < 600) print $0}' "$LOG_FILE" | head -n 5 | awk '{print "  " $0}'
echo "======================================"
