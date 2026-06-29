FROM ubuntu:24.04

ARG SPARROW_USER=sparrow
ARG SPARROW_GROUP=${SPARROW_USER}

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV SPARROW_RUNTIME=1
ENV NO_AT_BRIDGE=1
ENV LIBGL_ALWAYS_SOFTWARE=1

# -----------------------------------------------------------------------------
# Mozilla APT repository
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    ca-certificates \
    gnupg \
    wget \
    && install -d -m 0755 /etc/apt/keyrings \
    && wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O /etc/apt/keyrings/packages.mozilla.org.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" > /etc/apt/sources.list.d/mozilla.list \
    && printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' > /etc/apt/preferences.d/mozilla \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Base system and shell
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    sudo \
    openssh-server \
    cron \
    curl \
    wget \
    rsync \
    locales \
    keyboard-configuration \
    bash-completion \
    tmux \
    bash \
    procps \
    less \
    which \
    findutils \
    tree \
    man-db \
    manpages \
    manpages-dev \
    && locale-gen en_US.UTF-8 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Development tools
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    vim \
    git \
    gcc \
    g++ \
    make \
    cmake \
    gdb \
    clang \
    strace \
    ltrace \
    libc6-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Network and diagnostics
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    net-tools \
    iproute2 \
    iputils-ping \
    dnsutils \
    tcpdump \
    telnet \
    lsof \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Command-line utilities
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    htop \
    btop \
    ripgrep \
    fd-find \
    bat \
    fzf \
    jq \
    unzip \
    zip \
    p7zip-full \
    ncdu \
    plocate \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Desktop environment
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    xrdp \
    xfce4 \
    xfce4-terminal \
    dbus-x11 \
    xdg-utils \
    gvfs \
    x11-xserver-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Desktop applications
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    firefox \
    evince \
    file-roller \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Fonts and language support
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    fonts-dejavu \
    fonts-liberation \
    fonts-noto \
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    aspell \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Automatic upgrades
# -----------------------------------------------------------------------------

RUN apt-get update && apt-get install -y \
    unattended-upgrades \
    apt-listchanges \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Keyboard defaults
# -----------------------------------------------------------------------------

RUN sed -i 's/^XKBMODEL=.*/XKBMODEL="pc105"/' /etc/default/keyboard && \
    sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT="us"/' /etc/default/keyboard && \
    sed -i 's/^XKBVARIANT=.*/XKBVARIANT=""/' /etc/default/keyboard && \
    sed -i 's/^XKBOPTIONS=.*/XKBOPTIONS=""/' /etc/default/keyboard

# -----------------------------------------------------------------------------
# User account
# -----------------------------------------------------------------------------

RUN useradd -m -s /bin/bash "${SPARROW_USER}" && \
    usermod -aG sudo "${SPARROW_USER}" && \
    echo "${SPARROW_USER} ALL=(ALL:ALL) NOPASSWD: ALL" > "/etc/sudoers.d/${SPARROW_USER}" && \
    chmod 0440 "/etc/sudoers.d/${SPARROW_USER}"

# -----------------------------------------------------------------------------
# Startup scripts and cron jobs
# -----------------------------------------------------------------------------

COPY start-sparrow.sh /usr/local/bin/start-sparrow.sh
COPY config/cron.daily-upgrades /etc/cron.d/cron.daily-upgrades

RUN chmod +x /usr/local/bin/start-sparrow.sh && \
    chmod 0644 /etc/cron.d/cron.daily-upgrades

CMD ["/usr/local/bin/start-sparrow.sh"]
