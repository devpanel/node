ARG BASE_IMAGE=devpanel/nodejs:27-base-alpha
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
# openclaw requires --allow-scripts due to native daemon setup (Node 26.1.0+ required)
RUN npm install -g openclaw@latest --allow-scripts=openclaw

COPY scripts /scripts
RUN chmod +x /scripts/docker-entrypoint.sh

USER www

#=== Start
CMD ["/bin/bash", "-c", "/scripts/docker-entrypoint.sh"]
