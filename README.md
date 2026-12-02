# set-proxy

Browser proxy switcher. Manage a list of SOCKS5 / HTTP / HTTPS proxies, pick
one, and toggle routing through it.

<div align="center">
  <img src="389056.png" alt="set-proxy screenshot 1" style="display:inline-block; max-width:45%; margin:0 10px;">
  <img src="389059.png" alt="set-proxy screenshot 2" style="display:inline-block; max-width:45%; margin:0 10px;">
</div>

## Layout

| Path              | What it is                                            |
| ----------------- | ----------------------------------------------------- |
| `firefox/`        | Firefox MV2 extension — **load this**                |
| `chrome/`         | Chrome MV3 extension — **load this**                 |
| `build.sh`        | Builds the packaged `.xpi` / `.zip` copies           |
| `sign.sh`         | Signs the Firefox XPI through AMO                   |

No compilation is required. To install from source, point the browser at the
folder directly. To build the packages:

```sh
./build.sh          # both Firefox and Chrome
./build.sh firefox  # only set-proxy-firefox.xpi
./build.sh chrome   # only set-proxy-chrome.zip
```

The script validates JS syntax when `node` is available, requires
`manifest.json` at the archive root, and verifies each archive with `unzip -t`.

## Signing (Firefox)

Mozilla signs add-ons through AMO and requires developer API credentials.
Create them at <https://addons.mozilla.org/developers/addon/api/key/>, then either
export them:

```sh
export WEB_EXT_API_KEY='user:...'
export WEB_EXT_API_SECRET='...'
./sign.sh
```

or put them in a local `.env.signing` file (already gitignored):

```sh
chmod 600 .env.signing
# .env.signing:
WEB_EXT_API_KEY='user:...'
WEB_EXT_API_SECRET='...'

./sign.sh
```

The signed XPI is written to `web-ext-artifacts/`. Keep the API secret out of
the repository. AMO does not allow signing the same add-on version twice, so
bump `version` in `firefox/manifest.json` before re-signing an updated build.

## Install from source

**Firefox** — `about:debugging` → This Firefox → Load Temporary Add-on →
pick `firefox/manifest.json`.

**Chrome** — `chrome://extensions` → enable Developer mode → Load unpacked →
pick the `chrome/` folder.

## Usage

1. Click the extension icon to open the popup
2. Add a proxy: choose a type, enter host and port, click **Add**
3. Select a proxy from the list
4. Toggle the extension **ON** to route traffic through it

Ping results are cached per proxy, so opening the popup does not re-probe
anything. Use **Test** / **Test all** to refresh them on demand.

## Free proxy scanner

Open the free proxy page from the popup. Pick a country (or paste your own
`ip:port` / `proto://ip:port` list), and the extension probes each candidate,
adding the ones that respond. Scans can be stopped at any time.

Proxy lists come from public community sources (proxifly, iplocate). They are
unvetted — a proxy you add can see everything routed through it.

### Chrome caveat

Chrome has no per-request proxy API, so each probe temporarily makes its proxy
the browser's global proxy. A scan therefore interrupts your browsing until it
finishes or you stop it. The Firefox build routes probes per-request and has no
such effect.