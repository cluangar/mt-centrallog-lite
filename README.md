# mt-centrallog Lite

Self-hosted MikroTik central logging with rule-based threat detection, auto block/unblock, an MNDP network map with switch-port locate and MAC→IP/VLAN host lookup, one-click device WebFig console, device backup/restore (binary and reset-first `.rsc`), per-AP wireless client monitoring, and Telegram + email alerting. Docker Compose, SQLite, single-node.


**Current release: `1.5.789`** — pushed 2026-12-23. **Eight releases at once:** `1.5.782`–`1.5.788` were built and deployed on the portable box without a publish of their own, so this publish carries them beside `1.5.789` — the unmanaged-switch harvest wired into this edition, a Network Map timeline that prunes itself, stated cables you can list and edit from one panel, discovery that says which devices a box merely hears, and a vendor registry that names 30 switch brands and says which of them this box has a reader for. Everything from `1.5.781` and back is still inside these images — that release is the second row of the table below. Pin it with `./update.sh 1.5.789` — **no `--refresh` is owed by this release**: a per-file md5 diff of the twelve installer files against what this repo had already published reads **12 files / 12 files, 11 identical, 1 differing (`.env.example`)**, and `update.sh --refresh` re-fetches only `docker-compose.yml`, `update-mndp.sh`, `host_facts.sh`, `db_watchdog.sh`, `recover_db.sh` and `watchdog-cron.sh` — never `.env.example`, which only `install.sh` downloads. ⚠ **On every Lite client that already has the app open, ONE hard refresh is owed:** the entry bundle moved `index-Bn43tGzc.js` → `index-CmwCz-fq.js`.


- **A switch says who made it, and saying it is no excuse to stop reading (`1.5.789`).** SNMP boards identify themselves through `sysObjectID`, whose fifth number is the vendor's registered enterprise. The app's table of those numbers held 9 brands, so every other board — including this site's two Edimax switches — was stored as `unknown` even when its own MIBs answered. It now holds 30, every number re-verified 2026-12-23 against the IANA `enterprise-numbers` registry, and the Vendor-profiles card states which of them this box has a reader for: coverage is an ENABLED profile addressed at a component boundary, or shipped code — never a name. Ten popular brands also ship with their own MIB text, so **Fill the form** selects the modules and a profile needs no upload. ⚠ On this edition that card is the Full-side page; what Lite gains is the harvest the brands feed — see the `1.5.787` row below.
- **This box can now read the switches it could only see (`1.5.787`).** The poller has always written a `snmp_devices` row for a board it hears about — MNDP, or a router's neighbour naming a MAC — and until now nothing on a Lite box ever READ that row: the portable box holds 8 such boards (4 TP-Link, 1 Cisco, 3 MikroTik-MAC) with **0 rows** in `snmp_fdb_entries`, `snmp_vlan_ports`, `snmp_port_access`, `snmp_interface_stats` and `snmp_port_macs`, so the map drew a node with no ports, no hosts, no VLAN plan and no counters. The three harvesters Full runs — the SNMP walk, the TP-Link web reader and the SwOS (RB260GS / RB260GSP) web reader — are the same byte-identical code here now, armed through `.env` keys (`SNMP_ENABLED`, `SWOS_TARGETS`, `TPLINK_TARGETS`) and the `snmp_settings` row, because this edition ships no SNMP admin page. Every harvest here is READ-ONLY.
- **The timeline prunes itself, even on a box that keeps restarting (`1.5.788`).** The Network Map history prune ran *after every 24th capture* — and a capture count is process state while a row is only written when the map actually changes. Measured on the portable box: ~96 cycles a day produced ~20 stored timelines, the backend restarted more often than 24 cycles, and **471 of 653 stored timelines were older than the 14-day rule the box states**. The prune now asks the stored rows, every cycle, whether the oldest survivor is past retention.
- **You can list, edit and state hand-drawn cables from one panel (`1.5.786`).** Actions ▸ Stated cables lists every `manual-*` edge with both ends and both stored ports; Edit opens the same modal a double-click opens and Remove runs the same rebuild the canvas delete uses. Below the list, choosing a board that answers over SNMP offers only the far ends the payload's OWN edges already name — a page that cannot name a port does not invent one.
- **Discovery now says which devices a box merely hears (`1.5.785`).** The Discover panel asks a relay that runs on the host's own LAN, so on a box whose L2 belongs to another site it answers with THAT site's MikroTiks. `POST /devices/discover` now states `monitoredNetworks` (derived from the devices already in the table), `foreign` (how many addable candidates fall outside every one of them) and `boxLan`, instead of mixing the two sets.
- **A quiet site now says so, instead of storing a frame (`1.5.784`).** The change test behind Network History was being fed a clock-derived field (`snmpHostsAgeS`), so two builds of one live graph 9 seconds apart differed in 35 fields — all 35 of them that one — and the "nothing changed" verdict was unreachable. It is now excluded from the comparison, and only from the comparison: the stored frame keeps the age it measured, so a replayed frame still states its own age.
- **A rejected proposal holds its log group, and the Thai label names the group (`1.5.782`, `1.5.783`).** A suppressed group stays suppressed after a proposal is rejected instead of re-appearing in the next cycle, and the Thai label now names the group rather than the mechanism that held it.
- **Built, gated and published on the portable box.** The build tree was proven md5-equal to the source — **564 shared files, 0 differences, no one-sided name** — and rebuilt there (`./build.sh backend poller frontend`, 19 s: only the frontend image changed; the backend and poller builds were cache hits that returned the same ids `84f7c4d1ebf7` / `1068a48c13c3`). `deploy_smoke --edition lite` reads **ALL GREEN 1,065 PASS / 0 FAIL** against the running stack, including the served-UI rows that prove this edition GATES OUT the Full-side card — `snmpConfig.profiles.recognizedTitle`, `snmpConfig.profiles.recognizedMibs` and `data-vendor-mib-bundle` each read **0** in the served bundle while the mirrored catalogue keys are present — and `log_sweep --edition lite` reads **311 checks / 9 WARN / 0 FAIL / 0 ERROR**, no band moved. Two migrations ride along (`107_snmp_vendor_profiles`, `108_snmp_device_web_liveness`); Lite is disk mode, so a backend start applies any pending migration itself and an updating box runs no command.


**This repository installs the Lite edition only.** The same slices reached the **Full** edition as its own releases — `1.5.881` for the timeline prune and `1.5.883` for the brand registry (both 2026-12-23), each Full changelog bullet titled word for word like this release's — and the Full production box runs `1.5.884`. Full is not installable from here.


**What each version changed is one row in the table at the bottom of this page — the five most recent Lite releases.** Older releases are still downloadable: git tags run `v1.5.558`  …  `v1.5.789` and the registry is deeper (`1.5.286`  …  `1.5.789`, **87 tags per package**), so any of them can be pinned with `./update.sh 1.5.<N>`.


Everything published earlier is still in this build; each row builds on the ones above it.

**Images** — GHCR `:latest` == `1.5.789` on all five packages, each `:1.5.789` proven equal to its `:latest` by manifest digest read anonymously (**87 tags per package**): the new ones are `backend d2649dcc58ce…` · `poller e8fceb4bb5ab…` · `frontend 3f444535228f…`, while `nginx 3412cd7dfba3…` and `mndp-relay 78a9e605228a…` answer the identical digests they carried at `1.5.781` — true retags, proven by content read inside each image: `/etc/nginx/conf.d/default.conf` `8ce0a70c04ed…` equal to `nginx/nginx.conf` AND to the run-dir copy the container actually mounts, and `/app/app.py` `d7d242bf1efd…` equal to `mndp-relay/app.py`.


**Installer files** — `install.sh`, `update.sh` and `docker-compose.yml` last moved at `1.5.666`. Measured for this release, against what this repo had already published: **12 files / 12 files, 11 identical, 1 differing — `.env.example`** `951423323e1e…` → `18146a11f7b4…`, which is the new "Unmanaged-switch harvest (SNMP / SwOS / TP-Link)" section (+134 lines / −12) naming the keys this edition now configures through. `update.sh --refresh` re-fetches `docker-compose.yml`, `update-mndp.sh`, `host_facts.sh`, `db_watchdog.sh`, `recover_db.sh` and `watchdog-cron.sh` — never `.env.example`, which only `install.sh` downloads — so **`1.5.789` owes no `--refresh`**: an existing box keeps its own `.env` and reads the new keys from the template by hand if it wants the harvest armed.


**Previous releases, in short:**

| Version | What it fixed |
|---|---|
| `1.5.789` | **Eight releases at once: this box can read the switches it could only see, its timeline prunes itself, and a brand is a label now — never a licence to skip a read.** `1.5.782`–`1.5.788` were built and deployed on the portable box without a publish of their own, so this publish carries them. *The unmanaged-switch harvest is wired into this edition* — the SNMP walk, the TP-Link web reader and the SwOS (RB260GS / RB260GSP) reader are byte-identical copies here now, armed through `.env` keys and the `snmp_settings` row because Lite ships no SNMP admin page, and every harvest is READ-ONLY; *the Network Map timeline prunes from the stored rows every cycle* instead of after a capture count no box is guaranteed to reach (measured: 471 of 653 stored timelines past the box's own 14-day rule); *stated cables are listed, edited and removed from one panel*, offering only the far ends the payload's own edges name; *discovery says which devices a box merely hears* (`monitoredNetworks` / `foreign` / `boxLan`); *a quiet site says so instead of storing a frame* — the change test was being fed a clock value; *a rejected proposal holds its log group* and its Thai label names the group; *the vendor registry names 30 popular switch brands* and says which of them this box has a reader for, with ten brands' own MIB text shipped so a profile needs no upload. Two migrations ride along (`107_snmp_vendor_profiles`, `108_snmp_device_web_liveness`), applied by the backend start on a disk-mode Lite box. |
| `1.5.781` | **Three releases at once: a hand-drawn cable can no longer be drawn twice, and the Thai spells one counter one way.** `1.5.779` and `1.5.780` were built and deployed on the portable box without a publish of their own, so this publish carries them. *One drawn cable draws one line, on the map and in the replay* — a stated link stores the node ids of the screen that drew it, so the same cable drawn twice, or re-drawn after its board was re-registered under a different id, arrived as two links on two node pairs and every pair-keyed check read them as two cables, which is why Network History showed an uplink the map did not; stated cables are now compared on IDENTITY (managed id / MAC / host, either orientation) at the save (refused and audited `manual_link_dropped_duplicate`), at the render, and at the graph build that feeds the replay. *A duplicate uplink is refused the moment you draw it* — the identity question is asked before an edge exists, so the line never appears and an amber notice names the cable that owns the pair; cables to two different devices are untouched. *The Thai UI spells 'error counter' one way now* — `reports.hwChangesTitle` / `hwChangesEmpty` joined 11 catalog strings that already used the Thai word for error instead of a transliteration. Built and deployed on the portable box (535 shared files, 0 differences; `build.sh backend frontend` 48 s); proof on that box's own data: its 1 stated cable draws once and its redraw gesture is refused, against 4,752 other board-pair gestures allowed / 0 falsely refused. New digests `backend e85d2dfe21a6…` · `frontend f6c0cc6d5d82…`; `poller 9b9d5c92eee0…` + `nginx 3412cd7dfba3…` + `mndp-relay 78a9e605228a…` true retags; bundle `index-DnWuK3ub.js`; `deploy_smoke` **ALL GREEN 935 PASS**, `log_sweep` **310 / 7 WARN / 0 FAIL / 0 ERROR**. No migration ships. (#47 #322.) **No `--refresh` is owed by this release** (12 installer files measured, 12 identical, 0 differing). |
| `1.5.778` | **Three releases at once: the Hardware risk page gained an uptime ranking and a paged ledger, and the map stopped blaming itself.** `1.5.776` and `1.5.777` were built and deployed on the portable box without images of their own, so this publish carries them. *The uptime report, from the counters the devices already state* — Admin ▸ Hardware risk ranks the fleet least-stable-first over a fixed 30-day window, with the boot moment each device's newest health sample implies, the ↑/↓ toggle, a SITE filter and its own PDF section; on this edition the router half is live and the switch half is empty, because Lite ships no SNMP harvest. *The counter-change ledger pages like the rankings do* — 25 stored steps per page by default, 25 / 50 / 100 / 200 offered, and the footer names its unit "counter changes" because a row is one port's movement. *The map's stated-cable summary stops filing itself as a fault* — the summary passed the same counter twice, the call raised, and the pass's own `except` filed `topology.stated_cable_error` (3 records in 24 h, no summary); both branches now pass the counter dict once, so the fault event is gone and a summary states every counter the rule publishes. Applies migration `105` (`snmp_devices.site`) at the backend's own startup — no manual step. New digests `backend a33b25e8a99e…` · `poller 9b9d5c92eee0…` · `frontend f9460e0ca955…`; `nginx 3412cd7dfba3…` + `mndp-relay 78a9e605228a…` true retags; bundle `index--bBHzDTa.js`; `deploy_smoke` **ALL GREEN 929 PASS**, `log_sweep` **310 / 10 WARN / 0 FAIL / 0 ERROR**. (#318 #319 #320.) **No `--refresh` is owed by this release** (12 installer files measured, 12 identical, 0 differing). |
| `1.5.775` | **Two map fixes.** *A board drawn on a node that already existed now carries the address it was registered at* — three unmanaged CCTV boards drawn under their own registered MAC were merged into an existing node by a branch that stamped the SNMP flag and uplink port but never the row's address, so their cards printed `Router-` with no IP and no subnet; every Pass 1 branch now publishes the same fields. *Network History replays a device's uplinks the way the map draws them* — each frame now carries its own `chips` (`id`, `uplinkPorts`, `portLinkKinds`, `loopSuspect`) read out of the stored graph, the replay's cards draw the map's port-chip row from THAT instead of from today's map, and the chip table lives in one module both pages import. `1.5.774` (the replay fix) was never published on its own, so it rides in these images. Built and deployed on the portable box: gate **ALL GREEN 913 PASS**, log gate **311 checks / 9 WARN / 0 FAIL / 0 ERROR**, no migration. (#317 #316.) |
| `1.5.773` | **An access board's uplink is drawn on the board, not on a phantom node named for one of its ports.** A switch's neighbour is now named through the MAC the board publishes for the PORT that sent the frame — `ifPhysAddress`, harvested into the new `snmp_port_macs` table (migration `104`) and resolved by one shared pure module (`app/utils/port_identity.py` + `app/services/stated_identity.py`); a MAC that two boards both state stays unresolved unless the peer port's own negotiated rate separates the candidates. ⚠ **On this edition the schema arrives, the harvest does not:** Lite carries the table, the migration, the resolver and the tunables (a database restored from a Full box keeps the port MACs its boards stated), while the poller service that writes the rows and the map / `/ar` consumers are Full-only — measured on the Lite box after the deploy: `snmp_port_macs` **0 rows**, gate keys `stated_topo_p 0 · stated_loader_p 0 · stated_ar_p 0` against the Full dict's 4 / 1 / 1. Proof on the Full box: 36 rows for one unmanaged board, the phantom node the old rule invented gone from the live graph, the cable published in both directions on `/ar`. New digests `backend 20b0886b4612…` · `poller f0b6d81648fc…` · `frontend 31fbc2456d58…`; `nginx 3412cd7dfba3…` + `mndp-relay 78a9e605228a…` true retags; bundle `index-DDRY0ibt.js`; `deploy_smoke` **ALL GREEN**, `log_sweep` **311 / 11 WARN / 0 FAIL / 0 ERROR**. (#315.) **No `--refresh` is owed by this release** (12 installer files measured, 12 identical, 0 differing). |




> **Older releases stay available.** Git tags run `v1.5.558` … `v1.5.789`, the registry is deeper (GHCR `1.5.286` … `1.5.789`, 87 tags per package), and every one of them is cumulative — the image you pin today contains all of them. Pin an older release with `./update.sh 1.5.<N>`, and add `--refresh` if you want its helper scripts re-downloaded.

> **Repo status:** this repository ships the **installer + pre-built Docker images only**. The source lives in the private full repo. Everything here is what `install.sh` needs and what `docker compose pull` fetches.

## Videos

https://www.youtube.com/watch?v=5XYOWSiuobE

## Screenshots

![Dashboard — the left menu in its measured order, every row badged with the Alt key that opens it](screenshot/Dashboard.png)
![Left menu — the Admin group expanded: its label opens the landing page, ▸ expands the list, and each page carries its Alt+Shift key](screenshot/Sidebar_Shortcuts.png)
![Admin landing page — every administration page in one place, in the order the keys open them](screenshot/Admin_Home.png)
![Hardware risk — its own page under Admin: one card per device, findings grouped by subsystem, level filters, search, paging and the PDF export](screenshot/HardwareRisk.png)
![Network Map](screenshot/NetworkMap.png)
![Network Map — device card, live load and link legend](screenshot/NetworkMap2.png)
![Network Map — timeline, link-count history with A/B compare](screenshot/NetworkMap_Timeline.png)
![Network Map — RTT deep probe](screenshot/RttProbe.png)
![Network Map — toolbar menu](screenshot/NetworkMap_Menu.png)
![Network History — traffic replay & video export](screenshot/NetworkHistory_v2.png)
![PtMP / mesh wireless topology](screenshot/PtMP_Mesh.png)
![Devices — MNDP broadcast / subnet scan discovery](screenshot/Add_devices.png)
![Devices — every managed device and its per-row actions, including the one-click WebFig console](screenshot/Devices.png)
![Audit Logs — device-console (WebFig) sessions, each attributed to an operator and audited](screenshot/AuditLogs.png)
![Per-device stats — health, CPU, memory, temperature](screenshot/Statistic.png)
![DB Admin](screenshot/DbAdmin.png)
![DB Admin — data-hygiene suite](screenshot/DbAdmin_Hygiene.png)
![Reports — notification categories](screenshot/NotificationCategories.png)
![Users — 2FA, roles, recovery](screenshot/Users.png)
![Login](screenshot/Login.png)

## Quick install

```bash
curl -fsSL https://raw.githubusercontent.com/cluangar/mt-centrallog-lite/main/install.sh | bash
```

That single command:
1. Checks Docker + Compose v2 are available.
2. Auto-detects your LAN interface / subnet / gateway.
3. Downloads the compose file + `.env.example` into `~/mt-centrallog-lite/`.
4. Generates a strong `SECRET_KEY` and internal `BACKEND_API_KEY`.
5. Runs `docker compose pull`.
6. **Measures this host's LAN address** and records it in `./host_facts`, so the certificate, the address a router fetches from you, and the neighbour listener all name the network you are actually on (facts only — the values step 2 detected are already in `.env`).
7. Starts the stack (`docker compose up -d`).
8. Schedules the host **DB watchdog** in your crontab (every 10 min) — see [Database protection](#database-protection).

When it finishes: browse to `http://<your-server-ip>/` — default login **admin / admin1234** (change it on first login).

## Requirements

- Linux host (amd64). Tested on Debian 12, Ubuntu 22.04 / 24.04.
- Docker Engine 24+ with Compose plugin (`docker compose version` must work).
- Free TCP ports 80 + 443 (override via `WEB_HTTP_PORT` / `WEB_HTTPS_PORT` in `.env`), plus 8071–8080 for the one-click device WebFig console (fixed, up to 10 concurrent windows) and 5679 for the MNDP relay's own read-only API (`GET /devices`, `GET /query`). The backend's own port 8000 is **not** published to the host — every API call goes through nginx on port 80.
- A LAN interface reachable by your MikroTik devices (needed for MNDP broadcast discovery). The ipvlan parent is `MNDP_PARENT_IFACE` (default `eth0`; set it to `wlan0`/`wlo1` on a Wi-Fi host).

## Update

```bash
cd ~/mt-centrallog-lite
./update.sh              # pull :latest and recreate
./update.sh 1.5.778             # pin to a version (writes IMAGE_TAG to .env); 1.5.778 owes NO --refresh of its own — its installer diff is 12 files / 12 files, 12 identical, 0 differing
./update.sh 1.5.778 --refresh   # only worth running if your box pinned `1.5.770` and never ran `--refresh`: that release owed one for `host_facts.sh` + `db_watchdog.sh` (the first owe since 1.5.681), and `db_watchdog.sh` moved again after that tag — see *Installer files*
./update.sh --refresh    # also re-download the compose file, host_facts.sh, update-mndp.sh, and the three watchdog scripts

Your `sqlite_data/`, `backup_data/`, `capture_data/`, and `.env` are never touched by an update — only images swap.

Any database schema change a release needs is applied automatically the first time the new backend image starts — there's no separate migration step to run.

## Change LAN settings

If auto-detect picked the wrong interface, or your LAN moved:

```bash
cd ~/mt-centrallog-lite
./update-mndp.sh         # interactive prompts for MNDP_* + BACKEND_FETCH_URL
docker compose down && docker compose up -d    # recreate the macvlan_lan network
```

⚠ **Since `1.5.666` the box follows its own address.** `host_facts.sh` reads this host's route and re-derives the settings that describe where it is — `MNDP_SUBNET`, `MNDP_GATEWAY`, `MNDP_IP_RANGE`, the certificate's `TLS_SAN` and `BACKEND_FETCH_URL` — rewriting only a value that disagrees, after copying `.env` to a temporary backup, and changing nothing at all when no LAN can be detected. `./update.sh` runs it with `--apply`, so does `./start.sh up|start|restart` — a move therefore needs no hand-edit: the leaf gains the new address from the **unchanged site CA** (devices that already trust the CA need nothing else) and the address routers fetch from is corrected before a device is ever sent to it. `install.sh` runs it facts-only, because that script already detects the neighbour-listener values itself. `TLS_SAN_AUTO=false` / `BACKEND_FETCH_URL_AUTO=false` restore the hand-typed behaviour, and `./update-mndp.sh` still works when you want to set those values yourself. **What no script can do is rebuild the virtual interface:** because the ipvlan is bound to your wireless card, `docker compose down && docker compose up -d` (or `./start.sh restart`) is what recreates `macvlan_lan` — a plain `restart` of the containers reuses the stale network, and a container address on a LAN the box no longer touches is invisible to every API and map check.

## Uninstall

```bash
cd ~/mt-centrallog-lite
./uninstall.sh              # stops stack, prompts before deleting data
./uninstall.sh --keep-data  # keeps sqlite_data/ backup_data/ capture_data/
```

## What's inside

Five containers pulled from GHCR:

| Image | Purpose |
|---|---|
| `ghcr.io/cluangar/mt-centrallog-lite-backend` | FastAPI + SQLAlchemy async, REST API, threat engine, auto block/unblock |
| `ghcr.io/cluangar/mt-centrallog-lite-poller` | librouteros polling loop, MNDP scanner, DHCP/DNS/lease scraper |
| `ghcr.io/cluangar/mt-centrallog-lite-frontend` | React SPA (Vite build) |
| `ghcr.io/cluangar/mt-centrallog-lite-nginx` | Reverse proxy + the SPA cache rules. On first boot it creates a **persistent site CA** (`ssl_certs/ca.crt`, valid `TLS_CA_DAYS`, published at `http://<your-ip>/ca.crt` for devices to enrol) and signs a leaf from it — `CA:FALSE`, `serverAuth`, `subjectAltName` taken from **`TLS_SAN`**, valid `TLS_LEAF_DAYS` (800 d, inside Apple's 825-day cap). Re-issuing that leaf never re-breaks a device that already trusts the CA; changing `TLS_SAN` needs `docker compose up -d --no-build --force-recreate --no-deps nginx` |
| `ghcr.io/cluangar/mt-centrallog-lite-mndp-relay` | UDP host-relay so containers see MNDP broadcasts |

Plus one sidecar not built by us: `tecnativa/docker-socket-proxy:0.3` (narrows the backend's Docker access to `/containers/*` + `/images/*` — needed for the Service Status page and post-restore auto-restart).

## Features

**Included in Lite:**

*Logging & threats*
- Multi-device MikroTik log collection over the RouterOS API
- Rule-based threat detection (detection-rule CRUD) + automatic block/unblock into a `centrallog-blocked` address list
- IP whitelist management, including dynamic-DNS tracking of a whitelisted hostname
- Risk scoring (0–100, severity + recidivism + subnet concentration) with automatic escalation, GeoIP threat map
- Per-threat trace (what the device actually did) and a full audit log of every operator action
- Logs / Threats / Rules / Whitelist / Trace / Audit pages, system-log viewer, service-status page, API keys for machine access
- Since `1.5.689`: the left menu is ordered by **measured use** and every row shows its keyboard shortcut — **Alt 1-9 / Alt 0** for the main pages, **Alt+Shift 1-9** for the Admin group, following the rows your role actually sees — and the **ADMIN** heading opens an `/admin` landing page that lists every administration page with its key.

*Network map & discovery*
- MNDP network map: saved device positions, named views, undo/redo for moves, links, resets and views, Ctrl+K command palette — and a page that failed to load its saved layout never saves an empty one over it
- UDT **locate** — resolve an IP / MAC / hostname to the **switch and port** it is on, ranked best-first; hostname resolution runs through DHCP leases, static/cached DNS, and a live router probe
- Live per-link traffic load colouring, stale-link badging, and per-port chips on the device card that each state **what their link is** (uplink / backup / downstream / endpoint, coloured, evidence named on hover) with a **Show endpoint devices** switch to hide the access-port chips
- **Loop-storm watch**: a fleet-wide bridge loop detected from `bridge RX looped packet` log rows plus per-port rate spikes, announced once per episode, with an admin **Loop Storm** page that owns its settings and shows which ports are armed or tripped — plus opt-in use of the router's own loop protection and switch-chip storm limits, and the map colours the exact port each one is armed on
- Link-count timeline with A/B compare, and **Network History**: traffic replay over a time window with video export (WebM / MP4 / AVI)
- Per-device map tools: **Force update** (re-poll one device on demand and report the uplink it found) and **RTT deep probe** (ICMP path-quality classification to the neighbours heard on its ports)
- What-if view: `?mute=9,12` redraws the map as if those devices were gone, without touching them
- Device discovery by MNDP broadcast or by TCP subnet scan, with SNMP enrichment
- **Virtualisation layer** (since `1.5.722`, off until you set `HYPERVISOR_ENABLED=true`): VMware vCenter / stand-alone ESXi and Proxmox VE targets are harvested **read-only**, and their **virtual switches appear on the map as devices** — each named with its host (`vSwitch0 · esx03`), its guests drawn as port chips, its purpose note printed on the card, and its physical cables either stated by you or auto-detected from the MACs of the running guests (a detected claim carries a confidence and its evidence MACs, and never names a pnic). The **Hypervisors** page carries the host side: physical NICs, VMkernel adapters with the role you gave them, port groups with VLAN and the guests on them, and per-host CPU / memory / uptime / alarm state where the platform states it. Lite ships no `/ar` API, so this layer reaches the map and the page, not third-party consumers.

*Wireless*
- PtMP / mesh / WDS links drawn from each AP's own registration table (no controller required)
- Per-band (2.4 / 5 / 6 GHz) + per-SSID client counts on the map and in the device's Wireless tab, with per-client signal (dBm) and tx/rx rate
- Weak / poor-signal surfacing per AP, overloaded-AP chip on the map, and per-AP client-count history charted over time
- Client manufacturer badges from the IEEE OUI registry (offline lookup)

*Devices*
- Binary `.backup` save + restore (exact, reboots the device)
- `.rsc` save + restore in **both** modes: fast `/import`, and **reset-first** restore with a rescue bootstrap so the device always comes back reachable on its current management IP — plus assisted recovery hints (locate-by-MAC via neighbours) when it does not
- Multi-IP / multi-VLAN device records, self-IP and managed-device protection so the app never blocks itself, firewall-rule resync between DB and device
- Full hardware-health panel (temperature / voltage / current / fans across CCR / CRS / RB), interface + uptime + CPU/memory history
- One-click **WebFig console** from a device row (the **Web** button, plus the open icon in the Console modal) — a ticket-gated auto-logged-in session, up to 10 concurrent windows on ports 8071–8080, with every open / login / close written to the audit log. Since `1.5.573` the opening page discards the router's stored console session in the browser before handing over the credentials, so the console opens logged in every time (it previously could land on the router's own login page when that stored session had gone stale)

*Alerting*
- Telegram: threat alerts, device offline/back-online, job completion, database health, and a periodic digest; quiet hours and alert-storm coalescing; optional inline Block / Whitelist / View buttons (off by default, acted on only from the chats alerts are sent to)
- Email: report delivery, forgot-password reset, 2FA recovery codes
- A per-category checklist on the Reports page (Security / Firewall / DB-Health / Device / 🩺 Hardware since `1.5.684`) to mute a category without editing `.env`
- Since `1.5.678`: an optional **Top Data Consumers** section in the scheduled email report — who carried the most bytes through each monitored router (name or MAC, the hardware class its MAC prefix states, the switch and port it was seen on, and its Total with the RX-from-client / TX-to-client halves), beside a table of the links that carry too many MACs to attribute to one host, built only from data the poller already collects. Off until you tick it on the Reports page. **`1.5.691`** fixed that report's PDF: its long cells now wrap inside their own column instead of printing over the column border. **`1.5.692`** sizes every column from the rows being printed, so a name longer than the widest value measured at release time widens its column — borrowing from columns that have spare room — or states that it was shortened, and never prints across the border.
- Since `1.5.681`: a 🩺 **Hardware risk** ranking of every device from telemetry the app already stores — temperature, reboots dated from uptime drops and classified planned / power-loss / unexplained, link flaps per port per day, fibre RX power, fan and PSU state, and each port's own interface error counters (`rx-fcs` / `rx-align` / `rx-fragment` / `rx-too-long`, harvested in one call per device per cycle). It began as a card at the bottom of the Reports page and **since `1.5.687` is its own page** (**Admin ▸ Hardware risk**, `/hardware-risk`, also in the Ctrl+K palette), one card per device with findings grouped by subsystem, level filters, paging and a PDF export. Read-only, nothing written to a router, computed by a background scheduler and never by a page view.
- Since `1.5.684`: that card **speaks**. A device ENTERING the HIGH band sends one Telegram message naming it, its points and the finding that put it there. The first pass after a boot records the already-failing boxes and announces none of them, so an update is never an alert storm; a box that stays HIGH repeats only after `HW_RISK_ALERT_COOLDOWN_HOURS` (24, `0` = every rebuild); a box that heals and relapses is news again; more than 5 transitions in one pass arrive as ONE message naming them all. Nothing is sent unless the 🩺 Hardware row on the Reports checklist is ticked AND `TELEGRAM_HARDWARE_ALERTS` is on — both are, by default.
- Since `1.5.722`: each frame-error finding on that page carries its **trend** — `+49 between polls since 2026-12-01 10:00, ≈ 42/day over the 1.17 d the steps span, last change 2026-12-02 14:00` — beside a **Recent counter changes** list naming every port whose counters moved in the window, newest first. The steps live in `port_error_counter_history` (migration `095`), written only where a stated counter actually changed and storing both sides of the step; a count that went DOWN is badged as a reset (RouterOS restarts these counters at a boot or an interface re-init), a port with no stored step says so, and a span of minutes claims no daily rate.

*Accounts & security*
- Roles `viewer < analyst < operator < admin`, per-endpoint enforcement, admin "view as" preview, TOTP 2FA with one-time recovery codes, self-service password change and email password reset, login rate limiting + lockout with security alerts
- `SECRET_KEY` startup gate, security headers, upload caps, SSH host-key learn-and-verify, docker-socket-proxy sidecar instead of a raw `docker.sock` mount
- English + Thai UI

*Database protection*
- Scheduled rolling backups every `DB_BACKUP_INTERVAL_HOURS` (default 4) plus the timestamped ones you take from DB Admin — written **without disturbing the running database** (SQLite online-backup API, read-only sources) and integrity-verified, so a corrupt page is never copied into a backup
- **Opt-in** startup auto-heal — `DB_AUTOHEAL_ENABLED=true` (the shipped template sets `false`; turn it on especially on SD / eMMC / USB storage) — which promotes the newest clean, non-empty backup when the database is unusable
- DB Admin page: backup/restore (restore is staged, applied safely at next start), purge, vacuum (which also runs `ANALYZE` to refresh SQLite's query-planner statistics), disk-usage breakdown, and a data-hygiene suite that reconciles DB rows with the files actually on disk (import orphan device backups, drop rows whose file is gone, delete files with no row)
- Host **DB watchdog** (`db_watchdog.sh`, cron every 10 min) — see below
- The watchdog checks the **application** as well as the database file: a backend container reading `unhealthy`, exited, or left in `created` by a recreate that never finished, and a database that is alive but stuck losing the write lock, are each recorded (`app_down`, `app_contention`) and warned. Two opt-in switches let it repair itself — `DB_WATCHDOG_APP_RESTART` and `DB_WATCHDOG_RAMDISK_RESTART` — each gated on consecutive flagged runs plus a cooldown, and both `false` in the shipped template.
- Both the watchdog and the poller keep a **durable record** that survives a container recreate: `.watchdog/events.tsv` (one row per flagged watchdog run) plus `.watchdog/heartbeat`, and `sqlite_data/events/poller.tsv` (one row per flagged poller failure) plus its own `heartbeat`. Read them with `./db_watchdog.sh events <run-dir> [N]`. ⚠ **No rows is not evidence the process stopped** — at the default `critical` level a healthy run writes nothing, so the heartbeat file's mtime is the liveness signal.
- Read-only **diagnostics** for an admin: `GET /api/v1/system/diagnostics` returns the app config, the real container mount table, disk usage, a size-and-tables verdict for every backup, live-database facts and a masked copy of `.env`; `GET /api/v1/system/diagnostics/bundle` returns the same as a `tar.gz` with the log tails added. Nothing in that path runs a backup, a `VACUUM` or a topology build, and every database read is read-only.

**Not in Lite (available in the Full edition):**
- AI pattern detection, adaptive rule proposals, predictive pre-blocking — the Lite UI hides those sections, and since `1.5.602` nothing in this edition asks the server for them (an earlier build polled the AI-rule status endpoint every minute and took a 404 each time; log noise only, no effect on any Lite feature).
- SNMP network-topology mapping (FDB / LLDP / Q-Bridge / CapsMan), SNMP device discovery and the SNMP settings page
- Continuous subnet host scanning (`scanned_hosts`) — Lite's locate resolves from DHCP/DNS and live router probes
- RouterOS firmware upgrade/downgrade jobs (including optional-package staging)
- Bulk CLI runner
- Wireless analysis page (fleet-wide load + weak-signal table)
- MariaDB backend option, MCP server, AR Port-Map API
- AbuseIPDB / Tor / proxy reputation **lookups** — Lite's risk scorer reads the reputation table (`risk_scorer.py:91`) and scores it if rows exist, but Lite ships no reputation service to fill it
- Ramdisk database mode

**Nothing is waiting on this edition.** Every release in the table above is cumulative — the version you pin already contains all of them.

Lite and Full share the same DB schema and the same `.env` format — Lite → Full upgrade is a Docker image swap.

## Database protection (host watchdog)

`install.sh` and `update.sh` place three scripts next to your stack and add one crontab entry (`*/10`):

⚠ A plain `./update.sh` re-downloads those scripts **only when they are missing**. An install that already has them picks up a watchdog change by running `./update.sh --refresh` — the crontab entry is re-installed in the same step.

Every snapshot the watchdog accepts is left at `640` — including the one it takes through the backend container, whose own umask would otherwise travel out with `docker cp`. Every file the watchdog writes is group-readable at most.

| Script | Role |
|---|---|
| `db_watchdog.sh` | the single command: `install` · `remove` · `status` · (no argument) run one check |
| `watchdog-cron.sh` | manages the crontab entry only |
| `recover_db.sh` | deep repair — auto-elevates with sudo when it needs it |

It checks the database two ways (a read-only `integrity_check` **and** the backend's own error log), keeps verified snapshots and per-incident forensics in `.watchdog/`, and — when `DB_WATCHDOG_AUTORECOVER=true` — stops both writers, heals the backend, then restarts the poller. Repeated failures trip a circuit breaker that stops auto-retrying until a human looks; clear it with `./db_watchdog.sh rearm`.

- It runs **as you**, not root, and never resurrects a stack you deliberately stopped.
- It is opt-in for unreliable storage (SD / eMMC / USB): `DB_WATCHDOG_ENABLED=false` by default, set it `true` on those disks.
- Telegram pings for watchdog events follow the **DB-Health** category on the Reports page plus `TELEGRAM_DB_ALERTS`.
- **It works in every storage mode now.** `DB_WATCHDOG_RAMDISK_MODE=skip|disk|live|both` (default `skip`): `disk` checks the copy in `sqlite_data`, `live` runs `PRAGMA quick_check` on the live in-RAM database **inside the backend container**, `both` does the two. Auto-recovery is always refused on a ramdisk install — a lagging disk copy is never promoted over a live RAM database.
- If the check itself fails with `attempt to write a readonly database`, set `DB_WATCHDOG_PROBE_VIA_CONTAINER=true`: the check and the snapshot then run inside the backend container, as the user that owns the database, and the result is copied out. ⚠ **Never fix that failure with `chown` or `chmod` on the data directory** — a sidecar your user creates is one the containers then cannot open.
- A snapshot is only accepted when it is at least `DB_WATCHDOG_SNAPSHOT_MIN_BYTES` **and** actually contains tables — an empty file passes `PRAGMA integrity_check` with `ok`, so integrity alone is not a test. Keep-count is `DB_WATCHDOG_SNAP_KEEP`, and each kept snapshot is the size of your database: on a multi-GB database 24 is not a safe default.
- A probe that keeps failing stops being a whisper: after `DB_WATCHDOG_PROBE_FAIL_ALERT` runs in a row it says so out loud and names the cause, at most once per `DB_WATCHDOG_PROBE_ALERT_REPEAT_SEC`.

Manual checks: `./db_watchdog.sh status` · `crontab -l | grep watchdog`. Remove it with `./watchdog-cron.sh remove` (or `./uninstall.sh`).

## Tunables worth knowing

Everything lives in `.env` and `docker compose up -d` re-reads it. A few are worth naming:

| Key | Value in `.env.example` | What it does |
|---|---|---|
| `LOG_RETENTION_DAYS` / `INTERFACE_STATS_RETENTION_DAYS` / `THREAT_RETENTION_DAYS` | see `.env` | how far back logs, per-interface traffic samples and threats are kept |
| `WIRELESS_WEAK_SIGNAL_DBM` / `WIRELESS_POOR_SIGNAL_DBM` | `-75` / `-85` | the weak / poor client thresholds |
| `WIRELESS_OVERLOAD_CLIENT_COUNT` | `30` | how many associated clients turn an AP's map chip amber |
| `WIRELESS_FRESHNESS_MINUTES` | `60` | how old a client sample may be before it is dropped from the counts — must outlive one full poll pass of your fleet |
| `WIRELESS_STATS_SAMPLE_INTERVAL_MINUTES` | `15` | cadence of the per-AP client-count history behind the device chart |
| `TOPOLOGY_POLL_INTERVAL_SECONDS` | `900` | how often the poller re-reads neighbours / FDB / spanning-tree — the evidence the map is built from |
| `WIRELESS_REG_EDGES` / `WIRELESS_FLOOD_DEMOTE` | `true` / `true` | turn the controller-less wireless links (and their flood demotion) off when a map link looks wrong |
| `TOPOLOGY_BRIDGE_VLAN_PORTS` | `true` | let the bridge VLAN membership table localise which port a link was heard on; `false` restores the name/parent-only resolution |
| `TOPOLOGY_STP_PORT_MOVE` | `true` | let a spanning-tree claim correct the **ports** of a link the map already holds (a root port names the exact port of the switch it is cabled to). `false` restores the old behaviour: such a claim may create a link, never relabel one. In the published build from `1.5.630` (it entered the source tree at `1.5.627`) |
| `PORT_PAIRING_LOOKBACK_HOURS` | `24` | how far back `GET /api/v1/devices/{id}/port-pairing` reads link-flap and byte-counter evidence (the endpoint's own `hours=` overrides it, max 168). In the published build from `1.5.630`; the endpoint itself arrived at `1.5.627` |
| `POLLER_ERROR_BACKOFF_MAX_SECONDS` | `900` | the ceiling of the per-device error back-off ladder — how long a device that keeps failing is left alone before it is tried again |
| `TOPOLOGY_SNAPSHOT_INTERVAL_S` / `TOPOLOGY_SNAPSHOT_RETENTION_DAYS` | `900` / `14` (code defaults `15` / `14`) | link-count timeline capture tick + retention. The template deliberately captures every 15 min rather than every 15 s; the retention number can be overridden on **Admin ▸ Database Admin** (see the ⚠ below) |
| `MNDP_RELAY_DEBUG` / `MNDP_RELAY_HEARTBEAT_SEC` | `false` / `300` | the LAN relay: `true` logs every announcement it hears (one line per frame — useful only while debugging a network), and the heartbeat interval sets how often it prints its frames / port-hits / cached-devices summary. In the published build from `1.5.632` |
| `TLS_SAN_AUTO` / `BACKEND_FETCH_URL_AUTO` | `true` / `true` | let deploy/start re-derive this host's own address for the HTTPS certificate and for the address routers fetch from — `false` on either keeps exactly what you typed in `.env`. Both ship assigned in the published `.env.example` from `1.5.666` |
| `INTERFACE_COMMENT_AUTO_UPDATE` / `_INTERVAL_MINUTES` / `_PREFIX` / `_OVERWRITE` | `false` / `60` / `Uplink` / `false` | let the poller write `Uplink <peer>` comments on the ports its spanning-tree evidence identifies as uplinks — **off by default, so it never writes to a router until you opt in**; with `_OVERWRITE=false` a comment you typed is never replaced while a label the app wrote is still corrected |
| `LOOP_WATCH_ENABLED` / `LOOP_WATCH_INTERVAL_MINUTES` / `LOOP_WATCH_WINDOW_MINUTES` | `true` / `15` / `15` | the **read-only** storm watch: how often it re-reads the stored evidence and how far back each read goes — on by default, and it never touches a router. The look-back is **capped by** the check cycle, not floored by it: the defaults match (15 / 15, so every cycle is covered), a **shorter** look-back is honoured and the page states the stretch it leaves unchecked, and a wider one is read back down to the cycle. The measured reason both numbers matter: a 10-minute window under a 15-minute cycle left 425 looped-packet rows across 73 devices outside every assessment window during the 2026-11-19 storm |
| `LOOP_MIN_ROWS` / `LOOP_MIN_DEVICES` / `FLOOD_MIN_SPIKES` / `FLOOD_MIN_DEVICES` / `FLOOD_SPIKE_MBPS` / `FLOOD_SPIKE_FACTOR` / `LOOP_WATCH_REALERT_MINUTES` | `50` / `5` / `20` / `5` / `100` / `5` / `60` | what counts as a storm, and how often a continuing one is re-announced. The defaults sit in the measured gap between a quiet day (5 rows / 1 device, 7 spikes) and a real storm (453–961 rows across 61–84 devices) |
| `LOOP_GUARD_ENABLED` / `LOOP_GUARD_STORM_RATE_PCT` | `false` / `5` | device write: throttle broadcast/unknown-unicast/unknown-multicast flooding in the switch chip at this **cap** on each port's own link speed (1–100, `100` = unlimited; drawn as a slider beside its switch on **Admin ▸ Loop Storm**) — the share those frame classes may use while a storm is declared, not a load the port must reach. Only boards whose chip carries those words are written, and the poller says when a device has no such control |
| `LOOP_PROTECT_ENABLED` / `LOOP_PROTECT_MIN_PEERS` / `LOOP_PROTECT_MAX_PORTS` / `LOOP_PROTECT_DISABLE_TIME` | `false` / `3` / `8` / `5m` | device write: arm the router's own loop protection on multi-linked risk devices only, at most 8 ports per device per cycle, keeping a tripped port disabled for `5m` (a `0` or malformed value falls back to `5m`, because `0s` would leave the port down) |
| `TELEGRAM_LOOP_ALERTS` | `true` | storm notices, once per episode — also a checkbox on **Reports ▸ Notification Categories** |
| `TELEGRAM_*` | see `.env` | which alert types are sent, digest interval, quiet hours, inline buttons |
| `DB_WATCHDOG_ENABLED` / `DB_WATCHDOG_AUTORECOVER` / `DB_WATCHDOG_RAMDISK_MODE` | `false` / `true` / `skip` | the host watchdog: opt-in on unreliable disk, and what it does on a ramdisk install (see above) |
| `DB_WATCHDOG_PROBE_VIA_CONTAINER` / `DB_WATCHDOG_PROBE_FAIL_ALERT` / `DB_WATCHDOG_PROBE_ALERT_REPEAT_SEC` | `false` / `3` / `86400` | run the check and the snapshot inside the backend container when a root-owned data directory makes the host's read-only open fail, and how often a repeated failure is announced |
| `DB_WATCHDOG_SNAP_KEEP` / `DB_WATCHDOG_SNAPSHOT_MIN_BYTES` | `24` / `10000000` | how many snapshots are kept — each is as large as the database — and the floor below which one is thrown away and recorded as rejected |
| `DB_WATCHDOG_ERR_THRESHOLD` / `DB_WATCHDOG_ERR_WINDOW_MIN` | `3` / `12` | the second detection signal: backend `malformed` log lines counted over a plain wall-clock window |
| `EVENTS_ENABLED` / `EVENTS_DIR` / `EVENTS_LEVEL` / `EVENTS_LINES` | `true` / `/data/events` / `critical` / `2000` | the poller's critical-event record (`poller.tsv` + `heartbeat`) |
| `DIAGNOSTICS_INTEGRITY_MAX_MB` / `DIAGNOSTICS_BUNDLE_MAX_MB` / `DIAGNOSTICS_LOG_TAIL` | `500` / `25` / `500` | caps on the read-only diagnostics endpoints: integrity scanning, bundle size, per-container log tail |
| `HYPERVISOR_ENABLED` / `HYPERVISOR_POLL_INTERVAL_SECONDS` / `HYPERVISOR_TIMEOUT_SECONDS` | `false` / `900` / `30` | the VMware / Proxmox layer: **off until you turn it on**, then one read-only harvest per target per interval (a vCenter or stand-alone ESXi host, or a Proxmox VE node) over the management address you already gave the monitor — nothing in this path writes to a hypervisor. The third number is the ceiling on one target's read |
| `TOPOLOGY_LONG_GONE_HOURS` | `2` | how long an enabled device must be silent before it leaves the red **devices are not answering** notice and joins the grey **long gone** one, where the action is to fix the path or disable the entry. A value below the poll window is raised to the window, so a number that would erase the red band cannot do it silently; the bar actually applied is published as `long_gone_hours` |
| `TOPOLOGY_SPLICE_WIRE_GUARD` | `true` | a cable your own MikroTiks proved (a spanning-tree link, or one whose far-end port a neighbour's record states) is never replaced by a longer path inferred through an unmanaged switch — the splice stays as extra information on the direct link. `false` restores the old order, where that inference overrode the cable and its port labels. New in `1.5.750`; it changes nothing on a site that polls no unmanaged switch |
| `FDB_MUTUAL_SNMP_MEDIATION` | `true` | the map's FDB pairing pass refuses a managed↔managed pair that one unmanaged switch's own bridge table lists on two of ITS ports — a switch between two routers is not a cable between them. `false` restores the old behaviour (recreate, no rebuild). New in `1.5.759` |
| `TOPOLOGY_LLDP_SWITCH_LEG` | `true` | a link the map tiers LLDP is refused when the claimant's OWN bridge table names a switch on exactly the port the claim names AND that switch holds the two devices on two of its ports — one port carries one cable. The edge is demoted to two legs (`lldp_through_switch`), never deleted; `false` leaves the “LLDP-confirmed” line on the map. New in `1.5.759` |
| `TOPOLOGY_IDENTITY_ADDRESS_GUARD` | `true` | a name may not merge two identities. Same-named SNMP rows, same-named MNDP ghosts and a same-label ghost/SNMP pair collapse onto one node — right for one device seen through two MACs, wrong for two devices wearing one name. Refuses a merge when BOTH sides state an address and they differ; an address nobody states is no opinion. `false` restores the old merge-everything behaviour. New in `1.5.759` |
| `SNMP_FDB_MGMT_EDGE` | `true` (carried for template parity) | a managed device's own port and an unmanaged switch's own port, each learning the OTHER's MAC, is a cable. ⚠ The pass that writes those edges lives in the Full edition's map build and this edition registers no SNMP target, so it changes nothing on this box |
| `DB_SESSION_MAX_CONCURRENT` / `DB_SESSION_WAIT_S` | `120` / `20` (commented-off in the template; the code default applies) | how many HTTP requests may hold a database session at once, and how long one may queue for a permit before it is refused with **503 Server busy** and a `db.session_gate_timeout` WARNING naming `limit` / `held` / `waiting`. `0` = no bound (the behaviour before `1.5.759`) |
| `#PORT_ERROR_HISTORY_ENABLED` | `true` (commented-off in the template) | keep one step row per port whose stated frame-error counters actually changed (`port_error_counter_history`, migration `095`) — the history the 🩺 Hardware risk page's per-finding trends and its **Recent counter changes** list read. Off = the current snapshot only, and the list says nothing was stored |
| `DB_AUTOHEAL_ENABLED` | `false` in the template (the code default is `true`) | startup auto-heal |

⚠ **Since `1.5.650` the `LOOP_*` / `FLOOD_*` keys are only starting values.** The first time anyone saves **Admin ▸ Loop Storm**, the settings move into the database and that row wins: the poller re-reads it at the start of its next watch cycle (15 min), so a change on the page lands with no recreate, and editing those keys in `.env` afterwards does nothing until the row is deleted.

⚠ **Since `1.5.675` the retention keys are the same kind of setting.** `LOG_RETENTION_DAYS`, `THREAT_RETENTION_DAYS` and `TOPOLOGY_SNAPSHOT_RETENTION_DAYS` are starting values: the first save on **Admin ▸ Database Admin** writes that field into the `retention_settings` row and the row wins — the cleanup schedulers re-read it at their next daily run, so a change on the page needs no recreate — and **Reset** on a card returns that field to `.env` control. Purge Wireless History has no key of its own: it follows the log retention unless you give it its own number on its card.

⚠ Changing an app value needs `docker compose up -d` (a **recreate**), not `docker compose restart` — a restart does not re-read `.env`. The one exception is the `DB_WATCHDOG_*` keys: `db_watchdog.sh` reads them from `<run-dir>/.env` on every cron run, so a saved value takes effect on the next run with no recreate — and `export DB_WATCHDOG_…` before a manual run does nothing, because the file wins.

## License

TBD. Do not redistribute without permission until this section is filled in.

## Support

Issues + questions: [github.com/cluangar/mt-centrallog-lite/issues](https://github.com/cluangar/mt-centrallog-lite/issues)
