# ============================================================================
# Phase 1 / Step 3 -- Voucher tiers
#
# A "voucher tier" is a hotspot USER PROFILE. It carries speed, device count and
# session behaviour. The per-voucher allowances -- total time and total data --
# live on the individual user, because they are consumed and must be tracked per
# code (see 04-test-vouchers.rsc).
#
# rate-limit is written rx/tx as seen by the ROUTER, i.e. upload/download from
# the customer's point of view.
#
# shared-users=1 is the reuse guard while a code is live: one code, one device at
# a time. The permanent guard is limit-uptime/limit-bytes-total on the user --
# once spent, the code cannot log in again.
#
# The prices in the blueprint are illustrative and not decided; these profiles
# encode the *shape* of the tiers, not a pricing commitment.
# ============================================================================

/ip hotspot user profile
add name=v-1hour  shared-users=1 rate-limit=5M/5M   idle-timeout=5m keepalive-timeout=2m status-autorefresh=1m transparent-proxy=no add-mac-cookie=no comment="1 hour tier"
add name=v-3hour  shared-users=1 rate-limit=10M/10M idle-timeout=5m keepalive-timeout=2m status-autorefresh=1m transparent-proxy=no add-mac-cookie=no comment="3 hour tier"
add name=v-day    shared-users=1 rate-limit=10M/10M idle-timeout=5m keepalive-timeout=2m status-autorefresh=1m transparent-proxy=no add-mac-cookie=no comment="day pass tier"
add name=v-week   shared-users=2 rate-limit=10M/10M idle-timeout=5m keepalive-timeout=2m status-autorefresh=1m transparent-proxy=no add-mac-cookie=no comment="weekly tier, 2 devices"

# add-mac-cookie=no is deliberate: with cookies on, a device that already used a
# voucher gets logged straight back in without typing the code, which quietly
# breaks the "one-time code" promise during testing.

# ============================================================================
# Check: /ip hotspot user profile print
# ============================================================================
