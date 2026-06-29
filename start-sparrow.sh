cat > start-sparrow.sh <<'SCRIPT'
#!/bin/bash
set -e

SPARROW_USER="${SPARROW_USER:-sparrow}"
SPARROW_GROUP="${SPARROW_GROUP:-${SPARROW_USER}}"
SPARROW_HOME="${SPARROW_HOME:-/home/${SPARROW_USER}}"
SPARROW_RUNTIME_DIR="${SPARROW_RUNTIME_DIR:-/tmp/runtime-${SPARROW_USER}}"
SPARROW_SHELL="${SPARROW_SHELL:-/bin/bash}"

mkdir -p /run/sshd
mkdir -p /host-ssh

if ls /host-ssh/ssh_host_*_key >/dev/null 2>&1; then
  cp /host-ssh/ssh_host_* /etc/ssh/ || true
fi

ssh-keygen -A

cp /etc/ssh/ssh_host_* /host-ssh/ || true
chmod 600 /etc/ssh/ssh_host_*_key /host-ssh/ssh_host_*_key 2>/dev/null || true
chmod 644 /etc/ssh/ssh_host_*_key.pub /host-ssh/ssh_host_*_key.pub 2>/dev/null || true

if getent passwd "${SPARROW_USER}" >/dev/null 2>&1; then
  usermod -s "${SPARROW_SHELL}" "${SPARROW_USER}" || true
fi

mkdir -p "${SPARROW_HOME}/.ssh" "${SPARROW_HOME}/.cache" \
         "${SPARROW_HOME}/.config/xfce4" \
         "${SPARROW_HOME}/.local/share/applications"

chown -R "${SPARROW_USER}:${SPARROW_GROUP}" "${SPARROW_HOME}" || true
chmod 700 "${SPARROW_HOME}/.ssh" || true

if [ -n "${SPARROW_PASSWORD:-}" ]; then
  echo "${SPARROW_USER}:${SPARROW_PASSWORD}" | chpasswd || true
  passwd -u "${SPARROW_USER}" || true
fi

if [ ! -f "${SPARROW_HOME}/.ssh/authorized_keys" ]; then
  touch "${SPARROW_HOME}/.ssh/authorized_keys"
fi

chown "${SPARROW_USER}:${SPARROW_GROUP}" "${SPARROW_HOME}/.ssh/authorized_keys" || true
chmod 600 "${SPARROW_HOME}/.ssh/authorized_keys" || true

mkdir -p "${SPARROW_RUNTIME_DIR}"
chown "${SPARROW_USER}:${SPARROW_GROUP}" "${SPARROW_RUNTIME_DIR}" || true
chmod 700 "${SPARROW_RUNTIME_DIR}" || true

cat > "${SPARROW_HOME}/.config/xfce4/helpers.rc" <<'EOF'
WebBrowser=firefox
FileManager=Thunar
TerminalEmulator=xfce4-terminal
EOF

if [ -f /sparrow-config/sparrow.bashrc ]; then
  cp /sparrow-config/sparrow.bashrc "${SPARROW_HOME}/.bashrc"
elif [ ! -f "${SPARROW_HOME}/.bashrc" ]; then
  cat > "${SPARROW_HOME}/.bashrc" <<'EOF'
# Sparrow default bash configuration

export HISTFILE="$HOME/.bash_history"
export HISTSIZE=10000
export HISTFILESIZE=20000

alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'

PS1='\u@sparrow:\w\$ '
EOF
fi

cat > "${SPARROW_HOME}/.xsession" <<EOF
#!/bin/sh

export SHELL="${SPARROW_SHELL}"
export XDG_RUNTIME_DIR="${SPARROW_RUNTIME_DIR}"
export NO_AT_BRIDGE=1
export LIBGL_ALWAYS_SOFTWARE=1

mkdir -p "\$XDG_RUNTIME_DIR"
chmod 700 "\$XDG_RUNTIME_DIR"

setxkbmap -layout us -option ""

exec startxfce4
EOF

chown -R "${SPARROW_USER}:${SPARROW_GROUP}" "${SPARROW_HOME}/.config" "${SPARROW_HOME}/.local" || true
chown "${SPARROW_USER}:${SPARROW_GROUP}" "${SPARROW_HOME}/.bashrc" "${SPARROW_HOME}/.xsession" 2>/dev/null || true
chmod 755 "${SPARROW_HOME}/.xsession" || true

if [ -f /etc/xrdp/certs/sparrow.crt ] && [ -f /etc/xrdp/certs/sparrow.key ]; then
  sed -i 's|^certificate=.*|certificate=/etc/xrdp/certs/sparrow.crt|' /etc/xrdp/xrdp.ini
  sed -i 's|^key_file=.*|key_file=/etc/xrdp/certs/sparrow.key|' /etc/xrdp/xrdp.ini
fi

service cron start || cron || true

/usr/sbin/sshd &
/usr/sbin/xrdp-sesman &

exec /usr/sbin/xrdp --nodaemon
SCRIPT

chmod +x start-sparrow.sh
