# ============================================================================
# Phase 1 / Step 2 -- HotSpot + captive portal
#
# This is the enforcement point. Everything about a voucher -- how long, how much
# data, how fast, how many devices -- is decided here on the router, not by any
# app. Run 01-base-network.rsc first and confirm the router itself can ping out.
# ============================================================================

# --- Portal profile -------------------------------------------------------------
# dns-name is what the customer's browser shows instead of a bare IP. It must NOT
# be a real, resolvable domain and must not end in .local (Apple devices treat
# .local as mDNS). "portal.wifi" is safe.
#
# html-directory: the folder in Files where the portal pages live. We keep the
# stock "hotspot" folder untouched as a fallback and serve our own from "portal".
#
# login-by deliberately omits "cookie": with cookie login on, a device that has
# already used a code gets signed straight back in without typing it, which
# quietly breaks the one-time-code promise.
/ip hotspot profile
add name=hs-portal \
    hotspot-address=10.5.50.1 \
    dns-name=portal.wifi \
    html-directory=portal \
    login-by=http-chap,http-pap \
    use-radius=no

# --- The hotspot itself ---------------------------------------------------------
# addresses-per-mac=2 tolerates a phone that switches between IPv4 leases.
# idle-timeout reclaims a session when a device walks out of range, so a customer
# is not billed uptime for a phone in someone's pocket at the bus stop.
/ip hotspot
add name=hotspot1 \
    interface=bridge-lan \
    address-pool=hs-pool \
    profile=hs-portal \
    addresses-per-mac=2 \
    idle-timeout=5m \
    keepalive-timeout=2m \
    disabled=no

# --- Walled garden --------------------------------------------------------------
# Reachable BEFORE login. Keep this list short: everything here is free internet.
# Captive-portal detection URLs are what make the "Sign in to Wi-Fi" sheet pop up
# automatically on phones instead of the customer having to open a browser.
/ip hotspot walled-garden
add dst-host=portal.wifi comment="the portal itself"
add dst-host=connectivitycheck.gstatic.com comment="Android captive portal detection"
add dst-host=captive.apple.com comment="iOS/macOS captive portal detection"
add dst-host=www.msftconnecttest.com comment="Windows captive portal detection"
add dst-host=www.msftncsi.com comment="Windows captive portal detection (legacy)"
# Phase 2: Paynow endpoints get added here so an unpaid customer can reach checkout.

# --- Devices that should never see the portal -----------------------------------
# IP bindings with type=bypassed skip authentication entirely. Use for a printer,
# a CCTV camera, or your own laptop. Add the MAC, uncomment, run.
# /ip hotspot ip-binding
# add mac-address=AA:BB:CC:DD:EE:FF type=bypassed comment="office printer"

# ============================================================================
# At this point an unauthenticated client gets a DHCP lease and is redirected to
# the portal, but has no login page of ours yet and no vouchers to type in.
# Next: upload ../portal/* into the "portal" folder (see docs/phase1-setup.md),
# then run 03-voucher-profiles.rsc.
# ============================================================================
