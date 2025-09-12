#!/bin/bash

mkdir -p "/usr/local/bin"

cat > "/usr/local/bin/net-recover.sh" <<EOF
#!/bin/bash
IFACE="enp0s4"
TARGET="8.8.8.8"

# İnterneti test et
/usr/bin/ping -c 3 -W 2 $TARGET > /dev/null 2>&1

if [ $? -ne 0 ]; then
    # Ethernet arayüzünü networkctl ile resetle
    /usr/bin/networkctl down $IFACE
    sleep 2
    /usr/bin/networkctl up $IFACE

    echo "[$(date '+%H:%M:%S')] Internet resetlendi"
fi
EOF

chmod +x /usr/local/bin/net-recover.sh

mkdir -p "/etc/systemd/system"

cat > "/etc/systemd/system/net-recover.service" <<EOF
[Unit]
Description=Network watchdog fixer

[Service]
Type=oneshot
ExecStart=/usr/local/bin/net-recover.sh
EOF

mkdir -p "/etc/systemd/system"

cat > "/etc/systemd/system/net-recover.timer" <<EOF
[Unit]
Description=Run network recovery script every 5 minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min
Unit=net-recover.service

[Install]
WantedBy=timers.target
EOF

systemctl enable --now net-recover.timer
