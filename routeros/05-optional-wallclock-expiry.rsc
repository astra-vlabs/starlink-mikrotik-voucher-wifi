# ============================================================================
# Phase 1 / optional -- wall-clock expiry ("valid 24h from first login")
#
# READ THIS BEFORE RUNNING IT. It changes what a voucher means.
#
# Out of the box (03/04), a "day pass" is 24 hours of *connected time*: the
# customer can log out, come back tomorrow, and spend the rest. Simple, no
# moving parts, and the counter only runs while they are actually online.
#
# Most paid hotspots instead sell 24 hours of *wall-clock time from first
# login* -- the code dies at the same hour tomorrow whether it was used or not.
# RouterOS has no field for that, so it takes an on-login script that arms a
# one-shot scheduler the first time a code is used.
#
# Before enabling, set the clock. Expiry is only as good as the router's time,
# and the hAP lite has no battery-backed clock:
#   /system ntp client set enabled=yes servers=time.cloudflare.com
#   (v6: /system ntp client set enabled=yes primary-ntp=[:resolve time.cloudflare.com])
#
# Trade-off to accept: armed schedulers do not survive a reboot. If the router
# loses power, the codes that were counting down stop counting down, and their
# only remaining limits are uptime and data.
# ============================================================================

/system script
add name=voucher-start-clock policy=read,write,test source={
    # $user is supplied by the hotspot on-login hook.
    :local u $user
    :local sched ("exp-" . $u)
    # The window per tier lives inside the script on purpose: a :global set at
    # import time would vanish on reboot and every expiry would silently stop.
    :local windows {"v-1hour"=1h; "v-3hour"=3h; "v-day"=1d; "v-week"=7d}

    # A scheduler already exists => not the first login => nothing to do.
    :if ([:len [/system scheduler find name=$sched]] = 0) do={
        :local uid [/ip hotspot user find name=$u]
        :if ([:len $uid] > 0) do={
            :local window ($windows->[/ip hotspot user get $uid profile])
            :if ([:typeof $window] = "time") do={
                # interval with no start-time fires once, one interval from now.
                # The event then kicks the session, deletes the code, and removes
                # the scheduler entry itself.
                /system scheduler add name=$sched interval=$window \
                    comment="voucher wall-clock expiry" \
                    on-event=("/ip hotspot active remove [find user=\"" . $u . "\"]; \
                               /ip hotspot user remove [find name=\"" . $u . "\"]; \
                               /system scheduler remove [find name=\"" . $sched . "\"]")
            }
        }
    }
}

# Wire it to whichever tiers should expire by wall clock:
# /ip hotspot user profile set v-day  on-login="/system script run voucher-start-clock"
# /ip hotspot user profile set v-week on-login="/system script run voucher-start-clock"
#
# Test it with a throwaway tier set to a few minutes before trusting it with a
# day pass -- an on-login script that errors can block logins entirely:
#   /log print where topics~"script"

# ---------------------------------------------------------------------------
# No-scripting alternative, if you can live with the different meaning:
#   /ip hotspot user profile set v-day session-timeout=1d
# That caps a single continuous session at 24h -- but a customer who logs out
# and back in gets a fresh 24h, so only use it where that abuse is unlikely.
#
# Recommendation for the Phase 1 live test: leave this file alone. Sell
# connected-time vouchers, watch how real customers actually use them, then
# decide whether wall-clock expiry earns its complexity.
# ============================================================================
