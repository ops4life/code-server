FROM codercom/code-server:4.146.0

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
  && curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
  && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
  && apt-get update \
  && apt-get install -y --no-install-recommends \
    bubblewrap \
    cron \
    python3 \
    python3-pip \
    python3-venv \
    ansible-core \
    jq \
    libatomic1 \
    ripgrep \
    nodejs \
    gh \
  && pip3 install --no-cache-dir --break-system-packages --ignore-installed packaging \
    pre-commit \
    playwright \
    pytest \
    pytest-playwright \
    uvicorn \
  && ansible-galaxy collection install --no-cache -p /usr/share/ansible/collections \
    community.general community.docker ansible.posix \
  && PLAYWRIGHT_BROWSERS_PATH=/usr/local/share/playwright playwright install-deps chromium \
  && printf "# docker shortcuts\nalias dc='docker compose'\nalias dcr='docker compose restart'\nalias dx='docker compose up -d --build'\n" > /etc/profile.d/docker_aliases.sh \
  && usermod -l ubuntu coder \
  && usermod -d /home/ubuntu -m ubuntu \
  && groupmod -n ubuntu coder \
  && printf "\n# docker shortcuts\nalias dc='docker compose'\nalias dcr='docker compose restart'\nalias dx='docker compose up -d --build'\n" >> /home/ubuntu/.bashrc \
  && rm -rf /var/lib/apt/lists/* /tmp/* /usr/share/man/* \
  && find /usr/share/doc -type f ! -name copyright -delete \
  && find /usr/share/doc -type d -empty -delete \
  && find /usr/share/locale -mindepth 1 -maxdepth 1 ! -name 'en*' ! -name locale.alias -exec rm -rf {} +

ENV PATH="/home/ubuntu/.local/bin:${PATH}"
# Browser binaries come from the host (/opt/chromium, mounted via /opt:/opt, Playwright-managed by the
# Ansible `chromium` tag); only the shared libraries from `playwright install-deps` are baked in.
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/chromium
