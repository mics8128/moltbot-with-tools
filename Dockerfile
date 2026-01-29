# Start from the Moltbot (Clawdbot) base image
FROM ghcr.io/moltbot/moltbot:main

# Switch to root to install system dependencies
USER root

# 1. Install dependencies required by Homebrew
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    git \
    sudo \
    procps \
    file \
    && rm -rf /var/lib/apt/lists/*

# 2. Allow the 'node' user (default in many JS-based images) to use sudo without a password
# Note: If the base image uses a different user, replace 'node' with that username.
RUN echo "node ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch back to the non-root user
USER node
WORKDIR /home/node

# Manually install Linuxbrew
RUN git clone https://github.com/Homebrew/brew /home/node/.linuxbrew/Homebrew && \
    mkdir -p /home/node/.linuxbrew/bin && \
    ln -s /home/node/.linuxbrew/Homebrew/bin/brew /home/node/.linuxbrew/bin/brew


# 4. Update Environment Variables
# We add both the standard Linuxbrew path and the user-specific path to be safe
ENV PATH="/home/node/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:${PATH}"
ENV HOMEBREW_PREFIX="/home/node/.linuxbrew"
ENV HOMEBREW_CELLAR="/home/node/.linuxbrew/Cellar"
ENV HOMEBREW_REPOSITORY="/home/node/.linuxbrew/Homebrew"

# Verify brew is working
RUN brew --version

# Set the entrypoint back to what Clawdbot/Moltbot expects
# This allows the container to start the bot as usual
CMD ["moltbot", "start"]