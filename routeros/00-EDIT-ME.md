# Values to change before you paste anything

Every script in this folder is written to be pasted into a MikroTik terminal (Winbox > New
Terminal, or SSH) **in numeric order**. Before running them, decide these three things and edit the
lines flagged `# CHANGE:` in `01-base-network.rsc`:

| Setting | Default in the script | Notes |
|---|---|---|
| Wi-Fi SSID | `Guest-WiFi` | The name customers see. Brand name is still undecided in the blueprint, so this is a placeholder — change it, don't ship it. |
| Regulatory country | not set (line is commented out) | Uncomment and set your country so the radio uses legal channels/power. |
| Router admin password | not set by script | Set it yourself: `/user set admin password="..."`. |

The LAN subnet is `10.5.50.0/24`. This is deliberately unusual: your upstream router (and later
Starlink) almost certainly uses `192.168.0.x`, `192.168.1.x`, or `192.168.88.x`, and the MikroTik
LAN **must not** overlap the upstream subnet. Only change it if it genuinely collides.

Note that `192.168.88.1` is MikroTik's own factory default — after these scripts run, the router is
at **`10.5.50.1`**, not `192.168.88.1`.
