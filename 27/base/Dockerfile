# FROM node:27-bookworm
FROM node:27.0.0-alpha.0.2.0-bookworm

#== Arguments
ARG CODESERVER_VERSION="4.151.0"
#== Default Environments
ENV APP_ROOT=/var/www/html/
ENV USER=www
ENV GROUP=www
ENV UID=1000
ENV GID=1000
ENV SHELL=/bin/bash

ENV PORT=3000
ENV CODES_PORT=8080
ENV CODES_WORKING_DIR=$APP_ROOT
ENV CODES_USER_DATA_DIR=$APP_ROOT/.vscode
ENV CODES_ENABLE=yes

ENV NPM_GLOBAL_DIR=/home/${USER}/.npm-global
ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    sudo \
    curl \
    git \
    wget \
    nano \
    zip \
    unzip \
    python3 \
    python3-apt \
    ca-certificates \
    openssl \
    make \
    build-essential \
    libssl-dev \
    g++ \
    pkg-config \
    default-mysql-client \
    postgresql-client \
    libpq-dev \
    locales \
    rsync \
    jq \
    dnsutils \
    iputils-ping \
    procps \
    gnupg \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /app

ADD https://github.com/coder/code-server/releases/download/v${CODESERVER_VERSION}/code-server_${CODESERVER_VERSION}_amd64.deb /tmp/
RUN dpkg -i /tmp/code-server_${CODESERVER_VERSION}_amd64.deb \
    && rm /tmp/code-server_${CODESERVER_VERSION}_amd64.deb
RUN npm install -g pnpm@latest corepack@latest \
    && corepack enable pnpm \
    && corepack enable yarn \
    && corepack install -g yarn@stable
RUN sed -i -e 's/^# \(en_US.UTF-8 UTF-8\)/\1/' \
           -e 's/^# \(vi_VN UTF-8\)/\1/' /etc/locale.gen \
    && locale-gen \
    && update-locale LANG=en_US.UTF-8
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
    sh -s -- -y --profile minimal --default-toolchain stable \
    && rustc --version && cargo --version

#== Adding user
RUN getent group ${GID} || groupadd -g ${GID} ${GROUP}
RUN useradd --system --shell /bin/bash --create-home --home-dir /home/${USER} ${USER} \
    && adduser ${USER} www-data \
    && usermod -aG sudo ${USER} \
    && echo "www ALL=(ALL:ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN chown -R ${USER}:${GROUP} ${RUSTUP_HOME} ${CARGO_HOME}
USER ${USER}
RUN mkdir -p $NPM_GLOBAL_DIR \
    && npm config set prefix $NPM_GLOBAL_DIR \
    && echo "export PATH=$NPM_GLOBAL_DIR/bin:$PATH" >> /home/${USER}/.bashrc \
    && echo "export PATH=$NPM_GLOBAL_DIR/bin:$PATH" >> /home/${USER}/.profile

RUN mkdir ~/dev
RUN touch ~/dev/log
COPY scripts /scripts
RUN sudo chmod +x /scripts/docker-entrypoint.sh

WORKDIR ${APP_ROOT}
EXPOSE ${PORT}

#=== Start
CMD ["/bin/bash", "-c", "/scripts/docker-entrypoint.sh"]
