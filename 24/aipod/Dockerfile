ARG BASE_IMAGE=devpanel/nodejs:24-base
FROM ${BASE_IMAGE}

#== AI SDK + Tailscale layer
ENV TS_ENABLE=yes
# AI API keys — pass at runtime, never bake values into the image
ENV ANTHROPIC_API_KEY=""
ENV OPENAI_API_KEY=""
ENV GEMINI_API_KEY=""
ENV XAI_API_KEY=""
ENV LANGCHAIN_API_KEY=""

USER root

# Install Tailscale
RUN curl -fsSL https://pkgs.tailscale.com/stable/debian/bookworm.noarmor.gpg \
      | tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null \
    && curl -fsSL https://pkgs.tailscale.com/stable/debian/bookworm.tailscale-keyring.list \
      | tee /etc/apt/sources.list.d/tailscale.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends tailscale \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/tailscale /var/lib/tailscale

# Install AI SDKs globally
RUN npm install -g \
    @anthropic-ai/sdk \
    openai \
    @openai/codex \
    @google/genai \
    @ai-sdk/xai \
    ai \
    langchain

# AI coding CLIs: Gemini CLI, Claude Code, Grok CLI
RUN npm install -g @google/gemini-cli @anthropic-ai/claude-code @xai-official/grok \
      --allow-scripts=@anthropic-ai/claude-code,@xai-official/grok \
    && gemini --version && claude --version && grok --version \
    && rm -rf /root/.grok

# OpenClaw — supports Node >= 24.16.0 on the 24.x line
RUN npm install -g openclaw@latest --allow-scripts=openclaw && openclaw --version

# Paperclip (agent orchestration web app, replaces Traycer) — requires Node >= 24.11
# NOTE: install project-locally. `npm install -g paperclipai` leaves dependencies empty and the server fails to start.
RUN mkdir -p /opt/paperclip && cd /opt/paperclip && npm init -y >/dev/null \
    && echo 'allow-scripts=@embedded-postgres/linux-x64,opencode-ai,ssh2,protobufjs,cpu-features,@paperclipai/server' > .npmrc \
    && npm install paperclipai@latest \
    && chmod -R a+rX /opt/paperclip \
    && ln -sf /opt/paperclip/node_modules/.bin/paperclipai /usr/local/bin/paperclipai \
    && ln -sf /opt/paperclip/node_modules/.bin/pc /usr/local/bin/pc \
    && paperclipai --version \
    && npm cache clean --force

# Paperclip runtime defaults (off by default; set PAPERCLIP_ENABLE=yes to start)
ENV PAPERCLIP_ENABLE=no
ENV PAPERCLIP_HOME=/paperclip
ENV PAPERCLIP_PORT=3100

RUN mkdir -p /paperclip && chown www:www /paperclip
EXPOSE 3100

COPY scripts /scripts
RUN chmod +x /scripts/docker-entrypoint.sh

USER www

#=== Start
CMD ["/bin/bash", "-c", "/scripts/docker-entrypoint.sh"]
