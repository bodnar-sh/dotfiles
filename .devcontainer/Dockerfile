# bodnar-sh devcontainer
# Debian slim + nushell + bun + mise + git + gh
FROM debian:bookworm-slim

ARG USER_UID=1000
ARG USER_GID=1000
ARG USERNAME=bodnar

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl wget git unzip xz-utils \
      build-essential pkg-config libssl-dev \
      sudo gnupg \
    && rm -rf /var/lib/apt/lists/*

# GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

# Nushell (binary release)
RUN ARCH=$(uname -m) && \
    case "$ARCH" in \
      x86_64)  NU_ARCH=x86_64-unknown-linux-gnu ;; \
      aarch64) NU_ARCH=aarch64-unknown-linux-gnu ;; \
      *) echo "unsupported arch: $ARCH" && exit 1 ;; \
    esac && \
    curl -fsSL -o /tmp/nu.tar.gz \
      "https://github.com/nushell/nushell/releases/latest/download/nu-${NU_ARCH}.tar.gz" \
    && tar -xzf /tmp/nu.tar.gz -C /tmp \
    && find /tmp -name nu -type f -executable -exec install -m 0755 {} /usr/local/bin/nu \; \
    && rm -rf /tmp/nu*

# Non-root user
RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /usr/local/bin/nu ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

USER ${USERNAME}

# mise + bun (installed as the user so they land under HOME)
RUN curl -fsSL https://mise.run | sh \
    && curl -fsSL https://bun.sh/install | bash

ENV PATH=/home/${USERNAME}/.local/bin:/home/${USERNAME}/.bun/bin:${PATH}

WORKDIR /workspaces/code/github.com/bodnar-sh
