#!/bin/bash
# Generate SSL certificates and SSH keys locally

set -e

echo "Generating SSL certificate and SSH keys locally..."

# Create certs directory
mkdir -p certs

# Generate SSL certificate for HTTPS proxy
openssl req -x509 -newkey rsa:4096 -keyout certs/proxy.key -out certs/proxy.crt \
    -sha256 -days 365 -nodes \
    -subj "/C=US/ST=CA/L=San Francisco/O=VectorProxy/CN=ssh-http-proxy"

# Generate SSH keypair for sshproxy user
ssh-keygen -t ed25519 -f certs/id_ed25519 -N "" -C "sshproxy@ssh-http-proxy"

# Generate SSH host keys (persistent across deployments)
ssh-keygen -t rsa -b 4096 -f certs/ssh_host_rsa_key -N "" -C "ssh-http-proxy-host"
ssh-keygen -t ecdsa -b 256 -f certs/ssh_host_ecdsa_key -N "" -C "ssh-http-proxy-host"
ssh-keygen -t ed25519 -f certs/ssh_host_ed25519_key -N "" -C "ssh-http-proxy-host"

# Create authorized_keys file
cp certs/id_ed25519.pub certs/authorized_keys

# Set proper permissions
chmod 600 certs/proxy.key certs/id_ed25519 certs/ssh_host_*_key
chmod 644 certs/proxy.crt certs/id_ed25519.pub certs/authorized_keys certs/ssh_host_*_key.pub

echo "Generated certificates and keys:"
echo "  SSL Certificate: certs/proxy.crt"
echo "  SSL Private Key: certs/proxy.key"
echo "  SSH Public Key: certs/id_ed25519.pub"
echo "  SSH Private Key: certs/id_ed25519"
echo "  Authorized Keys: certs/authorized_keys"
echo "  SSH Host Keys: certs/ssh_host_*_key (persistent across deployments)"

echo ""
echo "SSH Public Key:"
cat certs/id_ed25519.pub

echo ""
echo "SSH Private Key (base64 encoded):"
base64 -w 0 certs/id_ed25519
echo ""