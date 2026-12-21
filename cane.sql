sudo systemctl status docker --no-pager | head -15
df -h / /var/lib/docker
sudo journalctl -u docker --since "2026-12-19" --no-pager | tail -30