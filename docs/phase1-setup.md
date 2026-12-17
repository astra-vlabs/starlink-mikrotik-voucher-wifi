# Phase 1 setup — from a bare hAP lite to a working captive portal

End state: customers see an open Wi-Fi network, get a "Sign in to Wi-Fi" prompt automatically,
type a voucher code, and are online. They can open a status page to see what is left and press
**Log out**, which cuts their internet immediately and stops the clock on their code.

Upstream today is your existing Wi-Fi router, handing internet to the MikroTik over an ethernet
cable. Starlink slots into the same port later without changing anything below.

## 0. Before you start

- MikroTik hAP lite (RB941-2nD-TC) and its power supply
- Two ethernet cables: upstream router → MikroTik `ether1`, and MikroTik `ether2` → your laptop
- [Winbox](https://mikrotik.com/download) on the laptop (the Windows 64-bit build)
- A phone to test with as a real customer would

Work over the cable, not over Wi-Fi. Several steps below reconfigure the wireless interface and
will drop a wireless session mid-command.

## 1. Cable it up

```
[ your Wi-Fi router ] --cable--> ether1 [ MikroTik ] ether2 --cable--> [ your laptop ]
                                          wlan1 ))) customers
```

`ether1` is WAN and stays outside the bridge. `ether2`–`ether4` and `wlan1` are the customer side.

## 2. Get into the router and wipe it

Open Winbox, click the **Neighbors** tab, and connect to the router **by MAC address** — not by IP.
MAC connection survives having no working IP configuration, which matters in the next step. User
`admin`, blank password on a factory device.

Open **New Terminal** and clear the factory configuration:

```
/system reset-configuration no-defaults=yes skip-backup=yes
```

The router reboots and comes back with nothing — no IP, no DHCP, no Wi-Fi. Reconnect by MAC in
Winbox. This blank slate is deliberate: MikroTik's default configuration contains a second bridge,
its own DHCP server and firewall rules that quietly fight the scripts below.

Set a password now, before the device ever faces customers:

```
/user set admin password="something-long"
```

## 3. Base network

Open `routeros/01-base-network.rsc`, edit the two lines marked `# CHANGE:` (Wi-Fi name, regulatory
country), then paste the whole file into the terminal.

Verify before going further:

```
/ip address print
```

Expect `10.5.50.1/24` on `bridge-lan`, plus an address on `ether1` leased by the upstream router.
If `ether1` has no address, the upstream box is not handing out DHCP on that port.

```
/ping 1.1.1.1 count=4
```

Expect replies. **Do not continue until the router itself can reach the internet** — a hotspot on
top of a broken WAN produces confusing symptoms that look like portal bugs.

Your laptop on `ether2` should now get a `10.5.50.x` address, and Winbox can reach the router at
`10.5.50.1`. Note that it is no longer at `192.168.88.1`.

If the upstream router also uses `10.5.50.x` (unlikely, but check), change the subnet in the script
before pasting — overlapping subnets on both sides of a NAT break in ways that are tedious to
diagnose.

## 4. HotSpot

Paste `routeros/02-hotspot.rsc`.

The moment this runs, unauthenticated clients are captive. Your laptop included — that is expected,
and Winbox still works because it connects at layer 2.

## 5. Upload the portal pages

In Winbox, open **Files**:

1. Find the existing `hotspot` folder. Select all of its contents and copy them into a new folder
   called `portal` (drag with Ctrl held, or copy/paste inside the Files window).
2. Drag the files from this repo's `portal/` directory into `portal`, overwriting
   `login.html`, `alogin.html`, `status.html`, `logout.html`, `error.html`, and adding `style.css`.

Step 1 is not optional. The portal needs `md5.js` and `errors.txt` from the stock directory; without
`md5.js` the login form falls back to sending codes in clear text over an open network, and without
`errors.txt` failed logins render blank.

Keep the original `hotspot` folder. If a portal edit ever breaks login, this one command sells
vouchers again while you fix it:

```
/ip hotspot profile set hs-portal html-directory=hotspot
```

## 6. Voucher tiers and test codes

Paste, in order:

```
routeros/03-voucher-profiles.rsc
routeros/04-test-vouchers.rsc
```

`04` creates four throwaway codes, the shortest being `TEST-AAAA-1111` at 10 minutes and 200 MB —
short on purpose so you can watch a voucher run out without waiting an hour.

Skip `05-optional-wallclock-expiry.rsc` for now. Read its header before deciding; it changes what a
voucher means and is better decided after you have watched real customers use one.

## 7. Test as a customer

On the phone, with mobile data **off**:

1. Connect to the Wi-Fi network. The captive portal sheet should open by itself within a few
   seconds. If it does not, browse to `http://portal.wifi`.
2. Enter `TEST-BBBB-2222`. You should land on "Connected" and then on whatever page you asked for.
3. Browse something. Then open `http://portal.wifi/status` — connected time, data used, and a
   **Log out** button.
4. Press **Log out**. Internet should stop immediately. Loading any page bounces you back to the
   login screen.
5. Log in again with the same code. It works, and the connected time carries on from where it
   stopped — that is `limit-uptime` behaving correctly.
6. Now use `TEST-AAAA-1111` and leave it streaming for ten minutes. RouterOS logs it off when the
   time is spent, and the code will not log in again.

Watch it from the router's side while you do this:

```
/ip hotspot active print
/ip hotspot user print detail
```

`docs/testing-checklist.md` is the fuller pass, including the things that only break on real
customer hardware.

## 8. Real voucher batches

On the laptop, from the repo root:

```powershell
.\tools\new-voucher-batch.ps1 -Count 50 -Tier v-1hour
```

You get a `.rsc` to import on the router and a `.csv` to print and to track sales against. Upload
the `.rsc` in Winbox **Files**, then:

```
/import file-name=vouchers-v-1hour-20260101-120000.rsc
/ip hotspot user print where comment~"v-1hour-20260101-120000"
```

Delete the test codes before you take any money:

```
/ip hotspot user remove [find comment="test voucher"]
```

## 9. Running it day to day

| Task | Command |
|---|---|
| Who is online | `/ip hotspot active print` |
| Kick one session | `/ip hotspot active remove [find user="CODE"]` |
| Kill a code entirely | `/ip hotspot user remove [find name="CODE"]` |
| Revoke a whole batch | `/ip hotspot user remove [find comment="batch <id>"]` |
| What a code has spent | `/ip hotspot user print detail where name="CODE"` |
| Let a device skip the portal | `/ip hotspot ip-binding add mac-address=AA:BB:CC:DD:EE:FF type=bypassed` |
| Back up the config | `/export file=config-backup`, then download it from Files |

Export the configuration after every change worth keeping. The hAP lite is cheap enough to fail, and
a saved `.rsc` turns a replacement device into a fifteen-minute job.

## 10. When it misbehaves

| Symptom | Cause to check first |
|---|---|
| No captive portal sheet on the phone | Walled garden entries from `02-hotspot.rsc` missing; or the phone cached DNS — forget the network and rejoin |
| Portal loads, correct code rejected | `md5.js` missing from the `portal` folder |
| "Invalid username or password" on a code you can see in the list | Typed with `0`/`O` or `1`/`I` confusion — the generator avoids those characters, so suspect a hand-made code |
| Portal shows raw `$(link-login-only)` text | Pages are outside the folder named in `html-directory`, or the markers are in a non-`.html` file |
| Logged in but no internet | The router's own WAN is down — `/ping 1.1.1.1` from the router |
| Everything crawls | Several devices sharing 2.4 GHz on an entry-level radio. That is the hAP lite's ceiling, not a config bug |
| Locked out after a bad paste | Winbox by MAC address, then `/system reset-configuration no-defaults=yes` and start again |

## 11. Swapping in Starlink

When the hotspot is proven, move the `ether1` cable from your router to Starlink and put the
Starlink router into **bypass mode** so the MikroTik owns routing, DHCP, firewall and the hotspot.
Nothing in these scripts changes: `ether1` is already a DHCP client and takes whatever address the
new upstream gives it.

Do the swap while you can still watch it. Expect a new public IP, a different latency profile, and
your first real look at how the shared connection behaves under Starlink's variability.
