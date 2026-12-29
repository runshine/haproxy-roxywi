FROM debian:bookworm-slim
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends haproxy openssh-server sudo python3 util-linux ca-certificates procps && rm -rf /var/lib/apt/lists/* && \
    useradd -m -s /bin/bash roxy && usermod -p '*' roxy && echo 'roxy ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/roxy && chmod 0440 /etc/sudoers.d/roxy && \
    mkdir -p /run/sshd /etc/haproxy /data /run/haproxy && \
    printf '%s\n' 'Port 22' 'HostKey /data/ssh_host_ed25519_key' 'PubkeyAuthentication yes' 'AuthorizedKeysFile /etc/ssh/authorized_keys' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' 'PermitRootLogin no' 'UsePAM no' 'AllowUsers roxy' 'Subsystem sftp internal-sftp' > /etc/ssh/sshd_config
COPY entrypoint /usr/local/bin/haproxy-entrypoint
COPY systemctl /usr/local/bin/systemctl
RUN chmod 0755 /usr/local/bin/haproxy-entrypoint /usr/local/bin/systemctl
EXPOSE 80 22
ENTRYPOINT ["/usr/local/bin/haproxy-entrypoint"]
