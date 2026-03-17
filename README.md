# Cloud-Based Log Monitoring & Deployment System

This project demonstrates a cloud-based log monitoring and automated deployment system engineered on an AWS EC2 instance. It fulfills robust CI/CD practices and incorporates intelligent Bash scripting for system monitoring, log analysis, and automated Docker container deployment with Nginx functioning as a reverse proxy.

## Key Features

- **Automated CI/CD**: Uses GitHub Actions to trigger deployments whenever code is pushed to the `main` branch.
- **Dockerized Environment**: The Node.js sample application and Nginx reverse proxy are tightly configured, easily reproducible, and scalable using Docker Compose.
- **Bash Automation**: Custom Bash scripts located in the `scripts/` directory provide automated log analysis, system health checking, and minimal downtime redeployments.
- **Nginx Reverse Proxy**: Configured to front the Node.js application, improving security and performance while formatting logs beautifully for easier parsing.

## Project Structure

```text
├── .github/workflows/    # CI/CD Pipeline (Deploy to EC2)
├── app/                  # Node.js Application source code
│   ├── Dockerfile
│   ├── package.json
│   └── server.js
├── nginx/                # Reverse proxy configuration
│   └── nginx.conf
├── scripts/              # Bash automation and monitoring tools
│   ├── deploy.sh
│   ├── health_check.sh
│   └── log_analyzer.sh
├── docker-compose.yml    # Orchestrates the containers
└── README.md             # This documentation
```

## Setup & Deployment Guide (AWS EC2)

### 1. EC2 Instance Preparation
1. **Launch an EC2 Instance**: Use Ubuntu Server 22.04 LTS or 24.04 LTS.
2. **Security Groups**: Allow incoming connections on:
   - Port 22 (SSH)
   - Port 80 (HTTP)
   - Port 443 (HTTPS - optional if setting up TLS later)
3. **Install Dependencies**: SSH into your server and install Docker and Git.
   ```bash
   sudo apt update
   sudo apt install docker.io docker-compose git -y
   sudo systemctl enable docker
   sudo systemctl start docker
   sudo usermod -aG docker ubuntu
   ```
   *(Ensure you log out and back in for group changes to take effect).*

### 2. GitHub Actions Secrets Configuration
To allow GitHub Actions to securely deploy to your EC2 instance, you need to add the following secrets to your GitHub repository settings (`Settings` > `Secrets and variables` > `Actions`):

- `EC2_HOST`: The public IP or DNS of your EC2 instance (e.g., `12.34.56.78`).
- `EC2_USERNAME`: Your SSH user (usually `ubuntu` for AWS Ubuntu VMs).
- `EC2_SSH_KEY`: The contents of your private SSH key (`.pem` or `.rsa` file). Ensure it doesn't require a passphrase.

### 3. Bash Scripts Usage

Make sure scripts have execution permissions:
```bash
chmod +x scripts/*.sh
```

- **Health Checks**: Monitors CPU, Memory, Disk, and Docker container state.
  ```bash
  ./scripts/health_check.sh
  ```
- **Log Analysis**: Parses Nginx access logs to reveal total requests, top paths hit, client IPs, and server errors.
  ```bash
  # Ensure Nginx is running and generating logs first!
  ./scripts/log_analyzer.sh /var/lib/docker/volumes/cloudlogmonitor_nginx-logs/_data/access.log 
  ```
  *(Note: The exact path to the docker volume might vary slightly depending on your directory name. You can use `docker volume inspect <volume_name>` to find the exact mount point).*

### 4. Application Behavior
The application runs on Port 3000 inside the Docker network. Nginx listens on 80.
- `GET /`: Welcome message.
- `GET /health`: JSON healthy status check.
- `GET /api/data`: Simulates data retrieval, with a 20% random chance to fail with a `500 Internal Server Error` to populate the logs nicely for analysis!

## Continuous Integration (CI/CD) Flow
1. Developer pushes code to `main`.
2. GitHub Actions runner SSH's into the remote EC2 instance.
3. It checks if the `cloud-log-monitor-deploy` directory exists; clones it if not, or runs `git pull` if it does.
4. It executes `scripts/deploy.sh` cleanly bringing down old containers and bringing up the newly built ones seamlessly.
