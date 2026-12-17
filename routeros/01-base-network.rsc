# ============================================================================
# Phase 1 / Step 1 -- Base network
# MikroTik hAP lite (RB941-2nD-TC), RouterOS v6 or v7
#
# ether1        = WAN, gets an address by DHCP from the upstream box
#                 (today: your existing Wi-Fi router. later: Starlink in bypass mode)
# ether2-4+wlan1 = LAN bridge, 10.5.50.0/24, router is 10.5.50.1
#
# Run this on a router that has been reset with no default configuration:
#   /system reset-configuration no-defaults=yes skip-backup=yes
# then reconnect with Winbox by MAC address and paste this file.
# ============================================================================

/system identity set name="hotspot-router"

# --- Bridge for everything on the customer side --------------------------------
/interface bridge
add name=bridge-lan protocol-mode=none comment="LAN + Wi-Fi + hotspot"

/interface bridge port
add bridge=bridge-lan interface=ether2
add bridge=bridge-lan interface=ether3
add bridge=bridge-lan interface=ether4
add bridge=bridge-lan interface=wlan1

/interface list
add name=WAN
add name=LAN
/interface list member
add interface=ether1 list=WAN
add interface=bridge-lan list=LAN

# --- Wi-Fi ---------------------------------------------------------------------
# Open network on purpose: access is gated by the captive portal, not by a Wi-Fi
# password. default-forwarding=no stops guests from talking to each other.
/interface wireless security-profiles
set [ find default=yes ] mode=none authentication-types=""

/interface wireless
# CHANGE: ssid= is the network name customers see.
# CHANGE: uncomment country= and set your regulatory domain, e.g. country=zimbabwe
set wlan1 \
    ssid="Guest-WiFi" \
    mode=ap-bridge \
    band=2ghz-b/g/n \
    channel-width=20/40mhz-Ce \
    frequency=auto \
    default-forwarding=no \
    hide-ssid=no \
    wireless-protocol=802.11 \
    distance=indoors \
    disabled=no
# set wlan1 country=zimbabwe

# --- WAN: take an address from whatever is upstream -----------------------------
/ip dhcp-client
add interface=ether1 disabled=no add-default-route=yes use-peer-dns=yes comment="WAN from upstream router / Starlink"

# --- LAN addressing -------------------------------------------------------------
/ip address
add address=10.5.50.1/24 interface=bridge-lan network=10.5.50.0 comment="LAN gateway"

/ip pool
add name=hs-pool ranges=10.5.50.10-10.5.50.254 comment="hotspot clients"

/ip dhcp-server
add name=dhcp-lan interface=bridge-lan address-pool=hs-pool lease-time=1h disabled=no
/ip dhcp-server network
add address=10.5.50.0/24 gateway=10.5.50.1 dns-server=10.5.50.1 comment="clients resolve through the router"

# --- DNS ------------------------------------------------------------------------
# allow-remote-requests=yes is required: the hotspot has to answer DNS for
# unauthenticated clients in order to redirect them to the portal.
/ip dns
set servers=1.1.1.1,8.8.8.8 allow-remote-requests=yes cache-size=4096KiB

# --- NAT ------------------------------------------------------------------------
/ip firewall nat
add chain=srcnat out-interface-list=WAN action=masquerade comment="LAN out to internet"

# --- Firewall -------------------------------------------------------------------
# Minimal and readable. The hotspot adds its own rules on top when it is created.
/ip firewall filter
add chain=input action=accept connection-state=established,related comment="accept established/related"
add chain=input action=drop connection-state=invalid comment="drop invalid"
add chain=input action=accept protocol=icmp comment="accept ICMP"
add chain=input action=accept in-interface-list=LAN comment="management + DNS + portal from LAN"
add chain=input action=drop in-interface-list=WAN comment="drop everything else from WAN"
add chain=forward action=accept connection-state=established,related comment="accept established/related"
add chain=forward action=drop connection-state=invalid comment="drop invalid"
add chain=forward action=drop connection-state=new in-interface-list=WAN comment="drop unsolicited WAN->LAN"

# --- Services -------------------------------------------------------------------
# Turn off what we do not use. www stays on: the captive portal is served over it.
/ip service
set telnet disabled=yes
set ftp disabled=yes
set api disabled=yes
set api-ssl disabled=yes
set www-ssl disabled=yes

/tool mac-server set allowed-interface-list=LAN
/tool mac-server mac-winbox set allowed-interface-list=LAN
/ip neighbor discovery-settings set discover-interface-list=LAN

# ============================================================================
# Check before moving on:
#   /ip address print          -> 10.5.50.1/24 on bridge-lan, plus a WAN lease on ether1
#   /ping 1.1.1.1              -> replies
# The router itself must reach the internet before the hotspot is worth adding.
# ============================================================================
