# Starlink + MikroTik Voucher Wi-Fi

A paid Wi-Fi hotspot kit. It turns a Starlink connection and a MikroTik router into a sellable, self-service internet access point. Customers join a branded network, land on a captive portal and redeem a voucher for timed, metered access.

## What's included

- `routeros/` – ordered RouterOS scripts: base network, hotspot, voucher profiles, test vouchers and optional wall-clock expiry. Read `00-EDIT-ME.md` first.
- `portal/` – custom hotspot captive-portal pages (login, status, logout, error).
- `tools/new-voucher-batch.ps1` – PowerShell script to generate voucher batches.
- `docs/` – phase 1 setup guide and testing checklist.
- `starlink-mikrotik-voucher-wifi-blueprint.md` – the full project blueprint, including the roadmap to an admin dashboard and Paynow payments.

## Getting started

1. Edit the values listed in `routeros/00-EDIT-ME.md` for your network.
2. Import the `.rsc` scripts in order on your MikroTik router.
3. Upload the `portal/` pages to the router's hotspot directory.
4. Generate vouchers with `tools/new-voucher-batch.ps1` and run through `docs/testing-checklist.md`.

Tested design target: MikroTik hAP lite for small deployments such as shops, offices and small accommodation.