FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    docker.io \
    ca-certificates \
    curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd /etc/ssh/host_keys /opt/terabits/apps \
    && useradd -m -s /bin/bash -G docker terabits-deploy \
    && usermod -p '*' terabits-deploy \
    && mkdir -p /home/terabits-deploy/.ssh \
    && chown -R terabits-deploy:terabits-deploy /home/terabits-deploy /opt/terabits/apps \
    && chmod 700 /home/terabits-deploy/.ssh \
    && chmod 755 /opt/terabits/apps

COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]