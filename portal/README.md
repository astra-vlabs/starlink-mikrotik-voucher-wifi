# Captive portal pages

These files are served **by the router**, not by a web server you deploy. They live in the
RouterOS Files list under a folder named `portal`, which is what `02-hotspot.rsc` points
`html-directory` at. Editing the portal means uploading files to the device.

## Uploading

Do not upload only these six files. RouterOS's hotspot needs support files that ship with the
default `hotspot` directory — `md5.js` above all, without which CHAP login silently fails, plus
`errors.txt`, `redirect.html`, `rlogin.html` and friends.

1. In Winbox, open **Files**, select everything inside the existing `hotspot` folder, copy it into
   a new folder named `portal`.
2. Drag the files from this directory into `portal`, overwriting the stock versions of
   `login.html`, `alogin.html`, `status.html`, `logout.html`, `error.html`, and adding `style.css`.
3. Leave the original `hotspot` folder alone. It is the fallback if a portal edit breaks login —
   `/ip hotspot profile set hs-portal html-directory=hotspot` gets customers online again in one
   command while you fix things.

`docs/phase1-setup.md` has the same steps with the surrounding context.

## The `$(...)` markers

`$(link-login-only)`, `$(chap-id)`, `$(error)`, `$(uptime)` and the rest are substituted by
RouterOS as it serves the page. They are not a templating language from any framework and they
only work in `.html` files inside the hotspot directory. Opening these pages directly in a browser
shows the raw markers — that is expected, and it means the portal cannot be previewed offline;
test on the device.

`$(if x) ... $(endif)` blocks are conditional on that variable being set.

## Login shape

A voucher is code-only: the code goes in as the **username** and the password is empty. That is why
`login.html` has a visible `username` field and a hidden empty `password` field. If you ever switch
to username+password credentials, both the form and the voucher generator have to change together.

`doLogin()` hashes the (empty) password with the CHAP challenge before submitting, which is why
`md5.js` must be present. If `md5.js` is missing the form still submits, falls back to PAP, and the
code travels in clear text over an open Wi-Fi network.

## Branding

`style.css` holds every colour; the name appears in each page's `<h1 class="brand">` and `<title>`.
The blueprint has not settled on a brand name, so the pages say "Guest Wi-Fi" as an obvious
placeholder. Change it in one pass when the name exists.
