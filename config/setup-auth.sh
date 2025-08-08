#!/bin/bash
# Setup authentication for HTTP proxy

# Create password file for proxy authentication
# Default credentials: admin / password123 (change these for production!)
echo "admin:$(openssl passwd -apr1 password123)" > /app/config/passwd

# Create log directories
mkdir -p /var/log/squid
chown -R proxy:proxy /var/log/squid

# Set proper permissions
chown proxy:proxy /app/config/passwd
chmod 644 /app/config/passwd  # squid proxy user needs to read this
chmod 600 /app/config/proxy.key
chmod 644 /app/config/proxy.crt

echo "Authentication setup completed"
echo "SSH private key location: /home/sshproxy/.ssh/id_ed25519"
echo "HTTP proxy credentials: admin / password123"
