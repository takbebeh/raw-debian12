# Debian 12 (bookworm) VPS + tunnel SSH Pinggy
FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

# Debian base tidak punya user manusia selain root, tapi hapus juga
# user default umum kalau suatu hari muncul dari base image lain.
RUN for u in ubuntu debian user pi vps admin; do \
      if id "$u" >/dev/null 2>&1; then userdel -r "$u" 2>/dev/null || true; fi; \
    done

# Debian 12 memakai /etc/apt/sources.list.d/debian.sources
RUN sed -i 's/^Components: .*/Components: main contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources 2>/dev/null || true

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates gnupg apt-transport-https software-properties-common \
        openssh-server openssh-client openssl sudo \
        curl wget \
        iproute2 iputils-ping net-tools dnsutils traceroute whois telnet nmap lsof \
        vim nano micro \
        htop btop ncdu \
        tmux screen less tree bat ripgrep fd-find jq zsh \
        unzip zip tar gzip bzip2 xz-utils p7zip-full \
        git build-essential cmake pkg-config autoconf automake libtool gcc g++ \
        python3 python3-pip python3-venv python3-dev \
        nodejs npm \
        rsync sqlite3 \
        locales ncurses-term \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# gotop - monitor resource sistem di terminal (fork yang masih dirawat)
RUN ARCH="$(dpkg --print-architecture)" && \
    if [ "$ARCH" != "amd64" ] && [ "$ARCH" != "arm64" ]; then ARCH="amd64"; fi && \
    curl -fsSL "https://github.com/xxxserxxx/gotop/releases/download/v4.2.0/gotop_v4.2.0_linux_${ARCH}.tgz" -o /tmp/gotop.tgz && \
    tar -xzf /tmp/gotop.tgz -C /usr/local/bin gotop && \
    chmod +x /usr/local/bin/gotop && \
    rm -f /tmp/gotop.tgz

# C.UTF-8 sudah tersedia di Debian, menghindari warning setlocale.
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV TERM=xterm-256color

RUN ln -sf /usr/bin/python3 /usr/local/bin/python \
    && ln -sf /usr/bin/pip3 /usr/local/bin/pip

# Banner login SSH: logo DEBIAN + informasi sistem.
COPY entrypoint.sh /entrypoint.sh
COPY welcome.sh /etc/profile.d/welcome.sh

RUN sed -i 's/\r$//' /entrypoint.sh /etc/profile.d/welcome.sh \
    && chmod +x /entrypoint.sh /etc/profile.d/welcome.sh

EXPOSE 22 8080

ENTRYPOINT ["/entrypoint.sh"]
