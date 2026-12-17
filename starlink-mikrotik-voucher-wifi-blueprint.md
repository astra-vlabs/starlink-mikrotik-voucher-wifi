# Voucher Wi-Fi Hotspot — Project Blueprint

## 1. Overview

A paid Wi-Fi hotspot service built on Starlink internet and a MikroTik router, where customers connect to a branded Wi-Fi network, hit a captive portal, and use a purchased voucher/token to get timed, metered internet access. The system can later grow into a full voucher-management platform with an admin dashboard and automatic payment-to-voucher generation via Paynow.

**Core value proposition:** Turn a single Starlink connection into a sellable, self-service internet access point for walk-in customers (shops, offices, small accommodation, public spaces), with no staff needed to manually manage sessions.

## 2. Current Hardware

- **Internet source:** Starlink dish/router
- **Router:** MikroTik hAP lite (RB941-2nD-TC)
  - Built-in 2.4 GHz Wi-Fi (no dual-band)
  - Entry-level device — suitable for small deployments (shop, office, small accommodation, testing), not for dozens/hundreds of simultaneous users
  - 4 Ethernet ports: Port 1 = WAN (from Starlink), Ports 2–4 = optional wired devices/additional APs

## 3. Network Architecture

```
STARLINK
   │  Ethernet
   ▼
MikroTik hAP lite (RB941-2nD-TC)
   │  Hotspot + DHCP + Firewall + User/session manager
   ▼
Built-in 2.4 GHz Wi-Fi
   │
 ┌─┼─┐
 ▼ ▼ ▼
Phone Laptop Phone
   │
   ▼
Captive Portal → Enter Voucher → INTERNET
```

- Starlink should be set to **bypass mode** where possible so MikroTik fully handles routing, DHCP, firewall, and hotspot control.
- MikroTik's built-in **HotSpot** feature manages the captive portal, redirects unauthenticated users, and validates vouchers.

## 4. Customer Flow

```
Customer
   │
   ▼
Connects to Wi-Fi (e.g. "Astra WiFi")
   │
   ▼
Captive Portal opens
   │
   ├── Has voucher? → Enter code → Internet granted
   │
   └── No voucher? → Buy Access
                          │
                          ▼
                  Pay online (Paynow)
                          │
                          ▼
                  Voucher auto-generated
                          │
                          ▼
                      Internet
```

## 5. Voucher System

Each voucher is a one-time-use token (e.g. `ASTRA-7K29-XP4Q`) that controls:

- ⏱ Session duration
- 📊 Data allowance
- 🚦 Speed/bandwidth limit
- 👤 Number of simultaneous devices
- 🔐 Expiration
- 🚫 Reuse prevention

Once time or data limit is hit, MikroTik automatically cuts access.

### Example voucher tiers

| Voucher | Duration | Data | Speed | Suggested Price |
|---|---|---|---|---|
| 1 Hour | 1 hour | 2 GB | 5 Mbps | $1 |
| 3 Hours | 3 hours | 5 GB | 10 Mbps | $2 |
| Day Pass | 24 hours | 10 GB | 10 Mbps | $3 |
| Weekly | 7 days | 30 GB | 10 Mbps | $10 |

Pricing above is illustrative — to be finalized based on Starlink data costs, target market, and competitor pricing.

## 6. Admin Dashboard (Phase 2 — Own Voucher Management System)

```
ADMIN DASHBOARD
   │
   ├── Generate Vouchers (batches of 100/500/1,000)
   ├── Set price / duration / data allowance / bandwidth
   ├── Disable / revoke tokens
   ├── View active sessions
   ├── View expired sessions
   └── Revenue reports
        │
        ▼
    MikroTik
        │
        ▼
  Captive Portal
        │
        ▼
    Customer
```

Planned admin capabilities:
- Create and manage voucher batches
- Track active vs. expired sessions in real time
- Revenue and usage reporting
- Enable/disable or revoke individual vouchers

## 7. Payment Integration (Phase 2)

- Integrate **Paynow** so a customer without a voucher can pay online directly from the captive portal.
- On successful payment, the system automatically generates and delivers a session token — no manual voucher handling required.

## 8. Branded Captive Portal

Custom login page, e.g.:

```
Welcome to [YOUR WIFI NAME]

Enter your access code
[____________]

LOGIN

Don't have a code?
BUY ACCESS
```

To be styled with logo, colors, and branding once a name/brand is chosen for the service.

## 9. Build Phases

**Phase 1 — MVP on existing hardware**
- Configure Starlink → MikroTik WAN (bypass mode if possible)
- Set up MikroTik DHCP, firewall, Wi-Fi
- Configure MikroTik HotSpot + captive portal
- Create manual voucher batches with time/data/speed limits
- Custom-branded login page
- Test with a small set of real users

> **Status:** the Phase 1 configuration is written and lives in this repo — `routeros/` (router
> config, voucher tiers), `portal/` (captive portal pages), `tools/new-voucher-batch.ps1` (voucher
> batches). Follow `docs/phase1-setup.md` to apply it, and `docs/testing-checklist.md` before taking
> money. The remaining Phase 1 work is the live test with real users; its load numbers are the input
> to the hardware question in section 10.

**Phase 2 — Automation & scale**
- Build admin dashboard (voucher generation, sessions, revenue reporting)
- Integrate Paynow for automatic pay → voucher generation
- Evaluate upgrading hardware (dual-band AP / more capable MikroTik router) if simultaneous user count grows beyond what the hAP lite can handle

**Phase 3 — Multi-site expansion**
- Replicate the setup across additional Starlink + MikroTik locations
- Centralize voucher/revenue reporting across sites

## 10. Open Questions / Decisions Needed

- Brand name for the hotspot service
- Final voucher pricing and tiers
- Target deployment location(s) and expected concurrent users
- Whether/when to upgrade beyond the hAP lite (dual-band AP, higher-capacity MikroTik)
- Hosting for the admin dashboard once built (Phase 2)
