# ============================================================================
# Phase 1 / Step 4 -- A handful of vouchers to test with
#
# A voucher is a hotspot user whose NAME is the code and whose password is empty.
# The portal asks for one code, not a username+password pair.
#
#   limit-uptime      total connected time the code is worth, counted only while
#                     logged in. Log out and the clock stops.
#   limit-bytes-total total data the code is worth, up + down combined.
#
# When either limit is reached RouterOS logs the session off and the code will
# not authenticate again. That is the reuse guard.
#
# These four are for YOUR testing -- short and cheap on purpose. Delete them before
# taking money: /ip hotspot user remove [find comment="test voucher"]
# Real batches come from ../tools/new-voucher-batch.ps1
# ============================================================================

/ip hotspot user
add name=TEST-AAAA-1111 password="" profile=v-1hour limit-uptime=10m limit-bytes-total=200M comment="test voucher"
add name=TEST-BBBB-2222 password="" profile=v-1hour limit-uptime=1h  limit-bytes-total=2G   comment="test voucher"
add name=TEST-CCCC-3333 password="" profile=v-3hour limit-uptime=3h  limit-bytes-total=5G   comment="test voucher"
add name=TEST-DDDD-4444 password="" profile=v-day   limit-uptime=1d  limit-bytes-total=10G  comment="test voucher"

# ============================================================================
# Useful while testing:
#   /ip hotspot active print                 who is online right now
#   /ip hotspot user print detail            codes, and how much each has spent
#   /ip hotspot active remove [find user="TEST-AAAA-1111"]   kick a session
#   /ip hotspot user reset-counters [find name="TEST-AAAA-1111"]  reuse a test code
# ============================================================================
