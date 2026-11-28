#!/bin/bash
set -euo pipefail

# Gera host keys persistentes no volume caso ainda nao existam (evita mudar fingerprint)
if [ ! -f /etc/ssh/host_keys/ssh_host_ed25519_key ]; then
  ssh-keygen -t ed25519 -f /etc/ssh/host_keys/ssh_host_ed25519_key -N ""
fi
if [ ! -f /etc/ssh/host_keys/ssh_host_rsa_key ]; then
  ssh-keygen -t rsa -b 4096 -f /etc/ssh/host_keys/ssh_host_rsa_key -N ""
fi

# Instala chave publica autorizada se montada ou passada via variavel
if [ -n "${DEPLOY_SSH_PUBLIC_KEY:-}" ]; then
  echo "${DEPLOY_SSH_PUBLIC_KEY}" > /home/terabits-deploy/.ssh/authorized_keys
elif [ -f /run/secrets/deploy_authorized_key ]; then
  cp /run/secrets/deploy_authorized_key /home/terabits-deploy/.ssh/authorized_keys
fi

if [ -f /home/terabits-deploy/.ssh/authorized_keys ]; then
  chown terabits-deploy:terabits-deploy /home/terabits-deploy/.ssh/authorized_keys
  chmod 600 /home/terabits-deploy/.ssh/authorized_keys
fi

chown -R terabits-deploy:terabits-deploy /opt/terabits/apps

# Inicia o daemon Docker interno (somente unix socket local, sem TCP)
dockerd --host=unix:///var/run/docker.sock &

# Aguarda o Docker interno ficar pronto
for i in $(seq 1 30); do
  if docker info >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

# Inicia OpenSSH em foreground
exec /usr/sbin/sshd -D -e