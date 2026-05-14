FROM node:26-slim

ARG PI_VERSION=0.73.1

COPY pi/ /opt/pi-defaults/
COPY docker/pi-entrypoint.sh /usr/local/bin/pi-entrypoint.sh

ENV PI_CODING_AGENT_DIR=/pi-config/agent

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git ripgrep fd-find tini && \
    ln -sf /usr/bin/fdfind /usr/local/bin/fd && \
    npm install -g "@mariozechner/pi-coding-agent@${PI_VERSION}" && \
    npm cache clean --force && \
    chmod +x /usr/local/bin/pi-entrypoint.sh && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
USER node
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/pi-entrypoint.sh"]
CMD []
