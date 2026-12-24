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

# Traycer CLI (installs/supervises the Traycer Host) — requires Node >= 22.13
RUN npm install -g @traycerai/cli && traycer --version

COPY scripts /scripts
RUN chmod +x /scripts/docker-entrypoint.sh

USER www

# Pre-install Traycer Host binary (baked in, no systemd required)
RUN traycer host install --no-service-register --accept-store-format-loss

#=== Start
CMD ["/bin/bash", "-c", "/scripts/docker-entrypoint.sh"]
