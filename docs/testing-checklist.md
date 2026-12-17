# Phase 1 test pass

Run this before the first paying customer. Everything here is testable on your desk with the
MikroTik fed by your existing Wi-Fi router — none of it needs Starlink.

Test from a **phone**, not a laptop. Phones are what customers use, and captive-portal detection,
DNS caching and MAC randomisation behave differently there. Mobile data off for every test, or the
phone quietly uses cellular and the portal appears to be broken when it is not.

## A. The router is sane

- [ ] `/ip address print` shows `10.5.50.1/24` on `bridge-lan` and a WAN lease on `ether1`
- [ ] `/ping 1.1.1.1 count=4` from the router gets replies
- [ ] `/ip dns print` shows `allow-remote-requests: yes`
- [ ] `/ip firewall nat print` has the masquerade rule
- [ ] `admin` has a password (`/user print`)
- [ ] The MikroTik LAN subnet does not overlap the upstream router's subnet

## B. A customer can get on

- [ ] The Wi-Fi network is visible under the name you set
- [ ] Joining it gets a `10.5.50.x` address
- [ ] The captive portal sheet opens **by itself** within ~10 seconds of joining — on Android
- [ ] …and on iPhone
- [ ] Browsing to any `http://` site while logged out lands on the portal
- [ ] A valid code logs in and the phone reaches the internet
- [ ] `/ip hotspot active print` shows that session on the router

## C. Logging out actually revokes access

This is the half most portals get wrong, so test it deliberately.

- [ ] `http://portal.wifi/status` shows connected time, data used, and a **Log out** button
- [ ] Pressing **Log out** shows the "Logged out" page
- [ ] Immediately after, loading any site bounces back to the login page — **no internet**
- [ ] The session is gone from `/ip hotspot active print`
- [ ] Logging in again with the same code works, and connected time resumes rather than resetting
- [ ] Closing the browser without logging out leaves the session running (expected), and it drops
      by itself after the 5-minute idle timeout once the phone leaves

## D. Limits are enforced

Use `TEST-AAAA-1111` (10 minutes, 200 MB) so this takes minutes rather than hours.

- [ ] Stream video until the time is spent — RouterOS cuts the session on its own
- [ ] The spent code is refused on a second login attempt
- [ ] `/ip hotspot user print detail` shows uptime/bytes consumed matching what you observed
- [ ] Data cap: burn 200 MB on a second code and confirm the session drops on the byte limit
- [ ] Speed cap: run a speed test and confirm it lands near the tier's `rate-limit`, not above

## E. Codes cannot be shared or reused

- [ ] With a code active on phone A, logging in with the same code on phone B is refused
      (`shared-users=1`)
- [ ] A code that has never been used is not in `/ip hotspot active print`
- [ ] Deleting a code kicks any live session using it:
      `/ip hotspot user remove [find name="CODE"]`
- [ ] A code that does not exist gives the portal's error message, not a blank page

## F. Failure modes a customer will actually hit

- [ ] Typing a code in lower case works (the form upper-cases it before submitting)
- [ ] Typing a code with a trailing space works (the form trims it)
- [ ] Submitting an empty form shows an error, not a crash
- [ ] Two phones on at once both work, and neither can see the other on the network
      (`default-forwarding=no`)
- [ ] Unplug the WAN cable while a customer is logged in: they lose internet but stay logged in, and
      recover when the cable goes back — no re-entering the code
- [ ] Reboot the router: vouchers, sessions-consumed counters and the portal all survive
- [ ] The portal looks right on a small phone screen, in both light and dark mode

## G. Before taking money

- [ ] Test vouchers removed: `/ip hotspot user remove [find comment="test voucher"]`
- [ ] A real batch generated, imported, and spot-checked by logging in with one printed code
- [ ] The batch CSV is stored somewhere you will still have next month
- [ ] Config exported and downloaded off the device: `/export file=config-backup`
- [ ] You know how to revoke a batch and to kick a session, without looking it up
- [ ] Brand name and prices settled — the portal still says "Guest Wi-Fi" until someone changes it

## What this pass cannot tell you

Everything above is one or two devices on a desk. The hAP lite's real limit is concurrent users on a
single 2.4 GHz radio, and the only way to find it is a live test with real customers in the actual
room. Watch `/ip hotspot active print` and the CPU graph during that test — those numbers are the
input to the Phase 2 hardware decision, which is still open in the blueprint.
