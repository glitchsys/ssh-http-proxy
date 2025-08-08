#!/bin/bash
# Startup script for ssh-http-proxy Docker container

set -e

echo "Starting SSH-HTTP Proxy service..."

# Display authentication credentials for logs
echo "=== SSH-HTTP Proxy Authentication Info ==="
echo "SSH User: sshproxy"
echo "SSH Port: 9022"
echo "SSH Private Key: /home/sshproxy/.ssh/id_ed25519"
echo "HTTP Proxy Port: 9443 (HTTPS)"
echo "HTTP Proxy User: admin"
echo "HTTP Proxy Password: password123"
echo "============================================="

# Show SSH public key for external configuration
echo "SSH Public Key:"
cat /home/sshproxy/.ssh/id_ed25519.pub
echo ""

# Note: SSH private key is pre-generated and available in the certs/ directory locally
echo "SSH Private Key is pre-generated - see local certs/id_ed25519 file"
echo "To change HTTP proxy credentials, edit config/setup-auth.sh"
echo "============================================="

# Create minimal necessary directories
mkdir -p /var/spool/squid /var/run/sshd

# Set minimal ownership (no logging dirs needed)
chown proxy:proxy /var/spool/squid
chmod 755 /var/run/sshd

# Skip squid cache initialization for faster startup (no caching anyway)

# Start supervisor
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
