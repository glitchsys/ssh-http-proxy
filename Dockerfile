# Use Ubuntu 24.04 minimal for smaller footprint and faster startup
FROM ubuntu:24.04

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Optimize for minimal memory and fast startup
ENV SQUID_CACHE_SIZE=4MB
ENV SSH_MAX_SESSIONS=5

# Install minimal required packages and clean up aggressively
RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    squid-openssl \
    openssl \
    supervisor \
    apache2-utils \
    && apt-get autoremove -y \
    && apt-get autoclean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /tmp/* \
    && rm -rf /var/tmp/* \
    && rm -rf /usr/share/doc/* \
    && rm -rf /usr/share/man/* \
    && rm -rf /var/cache/debconf/* \
    && rm -rf /etc/update-motd.d/* \
    && rm -rf /etc/motd \
    && touch /etc/motd

# Create the sshproxy user
RUN useradd -m -s /bin/bash sshproxy

# Copy pre-generated SSH host keys (persistent across deployments)
COPY certs/ssh_host_* /etc/ssh/
RUN chmod 600 /etc/ssh/ssh_host_*_key && chmod 644 /etc/ssh/ssh_host_*_key.pub

# Create SSH directory and copy pre-generated keys
RUN mkdir -p /home/sshproxy/.ssh
COPY certs/id_ed25519.pub /home/sshproxy/.ssh/id_ed25519.pub
COPY certs/authorized_keys /home/sshproxy/.ssh/authorized_keys
RUN chown -R sshproxy:sshproxy /home/sshproxy/.ssh && \
    chmod 700 /home/sshproxy/.ssh && \
    chmod 600 /home/sshproxy/.ssh/authorized_keys && \
    chmod 644 /home/sshproxy/.ssh/id_ed25519.pub

# Create directories for configuration
RUN mkdir -p /app/config /var/log/supervisor

# Copy configuration files
COPY config/ /app/config/
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Set up SSH configuration
RUN mkdir -p /var/run/sshd

# Copy pre-generated SSL certificates
COPY certs/proxy.crt /app/config/proxy.crt
COPY certs/proxy.key /app/config/proxy.key
RUN chmod 644 /app/config/proxy.crt && chmod 600 /app/config/proxy.key

# Create directories for Squid
RUN mkdir -p /var/lib/squid /var/log/squid /var/spool/squid && \
    chown -R proxy:proxy /var/lib/squid /var/log/squid /var/spool/squid

# Make setup script executable and run it
RUN chmod +x /app/config/setup-auth.sh && /app/config/setup-auth.sh

# Copy and set up startup script
COPY config/startup.sh /app/startup.sh
RUN chmod +x /app/startup.sh

# Expose SSH and HTTP proxy ports
EXPOSE 9022 9443

# Start services using startup script
CMD ["/app/startup.sh"]
