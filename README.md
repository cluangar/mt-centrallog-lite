# mt-centrallog Lite

Self-hosted MikroTik central logging with rule-based threat detection, auto block/unblock, an MNDP network map with switch-port locate and MAC→IP/VLAN host lookup, one-click device WebFig console, device backup/restore (binary and reset-first `.rsc`), per-AP wireless client monitoring, and Telegram + email alerting. Docker Compose, SQLite, single-node.

**Current release: `1.5.770`** — pushed 2026-12-16. This publish carries **eleven** Lite releases at once: `1.5.760` … `1.5.770` were built and deployed on the production box but never had images of their own, so the images you pull today hold all of them, and the changes are listed below newest first. Pin it with `./update.sh 1.5.770` — **`--refresh` IS owed**: a per-file md5 diff of the twelve installer files against what `1.5.759` published reads **12 files / 12 files, 9 identical, 3 differing — `.env.example`, `host_facts.sh`, `db_watchdog.sh`**, and two of those three are files `update.sh` re-downloads, so run `./update.sh 1.5.770 --refresh`. **You do not have to edit your `.env`**: every new key already defaults in the code to the value written in `.env.example`, and each one is a switch you can set back to the previous behaviour with `=false` (recreate, no rebuild). ⚠ **One hard-refresh owed** — the page this release serves is `index-8qMHxg4S.js`.

- **An alert's dashboard link now opens the thing the alert names.** `FRONTEND_BASE_URL` was empty on every box, so no alert had ever carried `View in dashboard →`, and the links that did exist pointed at `/devices?id=7` — a parameter no page consumed. An alert now opens the device it names, the threat it names and the audit row it left. (#308, `1.5.770`.)
- **A device-down alert names the cable to follow.** The 🔴 **Device OFFLINE** notice used to name the dead box and its address, and neither is actionable: the box is the thing that is not answering. It now states the uplink the poller already has on record — `Uplink: ether6 → ether24 on GSL-KBR-CORE-01 (192.168.254.1)` — the device's own spanning-tree root port and the port number its BPDU named, read from stored rows only, so the answer survives the outage it describes. (#306, `1.5.769`.)
- **The box re-points its own LAN settings, and its database files stop being world-readable.** `host_facts.sh --apply` now runs before every start on BOTH editions, so `BACKEND_FETCH_URL`, `TLS_SAN` and the `MNDP_*` keys follow the LAN the box is actually measured on (a block hand-picked inside that LAN is never moved), and a `0o027` write mask is applied at import in every service — including the one writer that named a mode in `os.chmod` and so overrode the mask, found by re-measuring the box after the mask shipped. (#301 / #302 / #303, `1.5.768`.)
- **A backup the router itself called partial is refused too.** A stored `.rsc` can pass the header test, carry no NUL bytes, and still be missing a menu — and the router says so in its own text: `#error exporting "/interface/vxlan/vteps" (timeout)`, measured in a stored backup holding 34 menus with one absent. The gate now reads that line and names the menu in its refusal. (#298, `1.5.767`.)
- **A device backup is refused when it is not a complete export.** Export text, read-back and restore now pass ONE gate, and the values are canonicalised the way RouterOS 6 writes them (`true`/`false` → `yes`/`no`, `10240` ↔ `10240KiB`), so a reset-restore cannot be stranded by a file that looked well-formed. (#296 / #297, `1.5.766`.)
- **The app now says why the map timeline has nothing new.** "No new frames" and "the capture is broken" used to look identical on screen; the payload now names the window it read and what it found inside it. (#281, `1.5.765`.)
- **Saving the map no longer overwrites what someone else saved.** A hand-drawn cable disappeared from the map with the operator's own name against it: a tab that loaded the map *before* the write autosaved its older 19-link blob and `save_layout` replaced it. A save is now a three-way decision, and the refusal carries a name the log gate can see. (#293, `1.5.764`.)
- **A cable you drew on the Network Map is now in the map's own data.** A manual link was cabling truth for the page and for the port-map contract while being invisible to everything else, because the build never read `topology_layout.manual_edges` — and the build is what writes `topology_snapshots`, the frames Network History replays and the source of the card chips. Pass 6.16 draws them into the build. (#290, `1.5.763`.)
- **A card is no longer named after a group address.** A `remote_chassis_id` like `19:00:00:00:00:00` or `0B:00:00:00:00:00` is not a station — a station's own MAC is always unicast — yet the map build invented a node for each, and one earned a DIRECT edge. A port name is only a port while the device states it now, and a chassis id is only a device if it is a station. (#282 / #283 / #284, `1.5.762`.)
- **Network History stops building the same map twice.** Its capture loop built a fresh graph every cycle while the same process already held a current one under the key the map's keepalive re-warms — most cycles spent a whole build only to hash the result and find nothing had changed, and a build that ran past the capture guard leaked a thread and two file descriptors. (#261, `1.5.761`.)
- **A busy box now says so before its caller has stopped asking.** The request-session gate queued a waiting call for 20 s while the client that polls this API gives up after 20 s of its own — the same number, reached independently — so every `503` this app wrote arrived after the caller had already closed its socket. The wait now lands inside the caller's budget. (#273, `1.5.760`.)
- **Built, gated and published on the portable box.** The tree was proven md5-equal to the source before building (**537 repo / 537 box files, 0 content drift, 0 one-sided**), the images were built on the box, and the fix was read back INSIDE them before any container was recreated. The deploy gate reads **ALL GREEN** against the running stack — including the served-UI check that the bundle the box answers really carries this release — and the log gate reads **309 checks / 14 WARN / 0 FAIL / 0 ERROR**, no band moved.

**What each version changed is one row in the table at the bottom of this page — the five most recent releases.** Older releases are still downloadable: git tags run `v1.5.558` … `v1.5.770` and the registry is deeper (`1.5.286` … `1.5.770`, **80 tags per package**), so any of them can be pinned with `./update.sh 1.5.<N>`.

Everything published earlier is still in this build; each row builds on the ones above it.

**Images** — GHCR `:latest` == `1.5.770` on all five packages, each `:1.5.770` proven equal to its `:latest` by manifest digest read anonymously (80 tags per package): new digests `backend 6d064258214d…` · `poller 46b01809e016…` · `frontend 49ac578b2d0c…`, while `nginx d762bf3ab420…` and `mndp-relay 78a9e605228a…` answer the identical digests they had at `1.5.749` and `1.5.750` (retags — 0 files moved under `lite/nginx/` or `lite/mndp-relay/`, verified by md5 inside the images against the source: `conf.d/default.conf 8ce0a70c04ed…`, `app/app.py d7d242bf1efd…`). Built on the portable box from a tree proven md5-equal to the source (**537 repo / 537 box files, 0 content drift, 0 one-sided**), gated before the recreate (the nginx image carries its baked site config; the backend image imports clean and holds no directory named like a file), and the deploy gate reads **ALL GREEN** against the running stack; the log gate reads 309 checks / 14 WARN / 0 FAIL / 0 ERROR. The backend published here also carries BACKLOG **#312** — a map-health count is now graded against the graph's own build instant, so a device polled *after* that graph was built is reported as `managed_isolated_pending_rebuild` instead of a must-be-zero fault — which earned **no changelog bullet** (a monitoring column, not a UI change), so the version number did not move when it shipped.

**Installer files** — `install.sh`, `update.sh` and `docker-compose.yml` last moved at `1.5.666`; **`host_facts.sh` and `db_watchdog.sh` move at this release**. Measured before anything was copied into this repo, against what `1.5.759` published: **12 files / 12 files, 9 identical, 3 differing — `.env.example`, `host_facts.sh`, `db_watchdog.sh`**. Two of the three are files `update.sh` re-downloads, so **`--refresh` is owed for the first time since `1.5.681`**: run `./update.sh 1.5.770 --refresh`. The `host_facts.sh` change is the `--apply` path that re-points the four LAN keys when the box moves; the `db_watchdog.sh` change is its own write mask (`umask 027`, so the watchdog's state files and snapshots stop arriving world-readable — the distro copy had not carried it, this one does). **`db_watchdog.sh` then moved a SECOND time, after `v1.5.770` was published** (`5665c23b…` → `d308a6eb…`): a mask reaches only what the process wearing it writes, and that script's `via=container` path has the backend container write the snapshot copy — `docker cp` carries the mode the container gave it — so a snapshot landed world-readable where the mask was in force the whole run (measured: 806,264,832 bytes at 644 on a live box; 68 of its 101 snapshot events take that path). The script now names `640` on every snapshot it accepts, whichever route wrote it. **No image changed and no new tag was cut**, because `install.sh` and `update.sh` fetch these scripts from `main`: one more `./update.sh --refresh` picks the fix up, and that is the file the `v1.5.770` tag itself does not carry. The auto-purge retention days are edited on **Admin ▸ Database Admin** and the loop settings on **Admin ▸ Loop Storm**, and those stored rows win over `.env`.


**Previous releases, in short:**

| Version | What it fixed |
|---|---|
| `1.5.759` | **The Network Map renders again — one missing colour had blanked the whole app.** The page loaded, signed in and drew nothing — no map, no sidebar, no message, nothing in any log: the legend prints one row per card colour, this hand-ported page keeps its **own** copy of that colour table, and the row for an SNMP switch that answers its identity but refuses its MAC table was copied across without the colour. Reading a missing key throws and React unmounts the root. The colour is in this edition's palette now, and the fence that failed on it derives **every** colour key the page reads — the same class the vSwitch colour hit at `1.5.743`. Four fixes rode with it: the map stopped drawing cables its own evidence contradicts (both ends of a claimed link on two of one unmanaged switch's own ports is two legs, not one cable — the edge is demoted, never deleted), two switches wearing the same name became two cards and the header counts the cards it labels *Unmanaged* (`90 managed · 0 unmanaged · 81 links` measured live), a busy server answers an honest **503 Server busy** at the measured cap `DB_SESSION_MAX_CONCURRENT=120` instead of failing every request (997 of the container's 1,024 descriptors held by ~330 open database sessions) while a map build stopped re-copying its switch-table index once per device pair — **8,001 calls / 34.7 s → 0.284 s, exactly the same verdicts** — and the command palette no longer offers four pages this edition does not have, with a fence requiring every path it can offer to be a route the shipping edition has. Proof is a render: **90 device cards and 81 cables**, 0 console errors. (#270 #250 #252 #257 #258 #234 #260 #261a #268.) |
| `1.5.750` | **A cable your own MikroTiks prove is no longer hidden by an unmanaged switch.** Where the map knows an unmanaged switch (an HP, Cisco or SG300 polled over SNMP), it can see a link crossing that switch and draw it as a direct cable between the two managed devices on either side — the honest answer when neither side can name the far port. The step that does that used to also **replace** a cable the devices themselves had proved: an STP root-port link, or a spanning-tree link whose far-end port number a neighbour's own record states — evidence an unmanaged switch can only *complete*, never overturn. On the site this was found on, 20 of 84 direct cables were marked as such a longer path. The history replay re-reads every stored graph through the **same** rule and publishes what it changed (`splice_hides_lifted`, and per-frame `splice_hides`), so a viewer can tell a corrected history from a different one. New key `TOPOLOGY_SPLICE_WIRE_GUARD=true`. Built from a tree proven md5-equal to the source (474 shared files, 0 differing, 0 one-sided); digests `backend 379b5a93a690…` · `frontend dc32464621cd…`, with `poller dfc40fe565b8…`, `nginx d762bf3ab420…` and `mndp-relay 78a9e605228a…` retags. Bundle `index-Dmr9ylc4.js`. ⚠ Inert on a site that polls no unmanaged switch (`snmp_enabled: false`, 0 learned-MAC rows, 0 LLDP rows): no map there has a splice hide to lift. |
| `1.5.749` | **The Network Map opens instantly — the graph is kept warm in the background instead of rebuilt in front of you.** The map's cached graph was allowed to be 60 s old, the page refreshed every 60 s, and the fleet is only re-read every 5 minutes: on the production box 619 of 1,802 map loads in a day (34 %) waited 5–38 s for a rebuild that produced a graph no fresher than the one already on hand. The backend now re-warms the graph on the poller's own cadence and a map load is answered from it — 34 loads in a 9-minute window, median **0.111 s** (was 0.293 s), p90 **0.814 s** (was 9.958 s), the only slow ones being the first build after the update. Two new keys in `.env.example`: `TOPOLOGY_BUILD_CACHE_TTL_S=300` (how old a cached graph may be, and how often it is re-warmed) and `TOPOLOGY_MAP_STALE_S=420` (the oldest graph a map load may be served while that re-warm runs — `0` restores always waiting for a fresh build). The card now tells you how old its map is, and **Force update**, the map's **Refresh** button and saving a stated server cable still force a rebuild (16.5 s measured), with the very next load answered from the graph it just built in 0.092 s. Proven not to move a single cable: the deployed image and the new one were run against one frozen copy of the box's own database and produced **byte-identical payloads** (384 nodes / 6,566 edges and 389 / 6,571 at the two leaf settings). This published release also carries `1.5.748` (the saved-layout keep rule, deployed 2026-12-08, never published on its own). New digests `backend 2681361b898b…` · `frontend 3288347317f4…`; poller / nginx / mndp-relay retags; bundle `index-Dtn6rmNq.js`. |
| `1.5.747` | **Network History follows your Network Map — one colour rule, one set of filters.** The replay had grown its own copy of the card-colour rule and that copy was missing the devices that are not polled MikroTiks: a virtual switch came out the same green as a live physical switch, and an SNMP switch came out grey where the map draws it teal. Both pages now decide what KIND a card is first, then what STATE it is in. The replay also reads the filter set your map saved instead of offering a second set of tick boxes — its only own control left is `High-speed (1s/frame)` — and a leftover network filter no longer empties it (measured 90 → 5 before the guard, 90 → 95 after). On the box this was built on: the replay draws the same 90 cards its map draws, card for card in the same colour. This published release carries `1.5.742`–`1.5.746`, including the log-boot identity fix (`1.5.743`) that stops a rebooting router from overwriting its own archived history. New digests `backend ad3dadeffb28…` · `frontend 332c8137e61d…`; poller / nginx / mndp-relay retags; bundle `index-vM7FDwPM.js`. |
| `1.5.741` | **A skipped device poll now says why it was skipped.** When the poller's connection to a router breaks in the middle of a read the app throws the half-reply away — the correct refusal — but the record of it could blame a second, healthy read on the same box, filing a device that was answering normally as one that reports nonsense. The fault is now named for what actually happened (`mikrotik.harvest_skipped_socket_lost`, written to `events/poller.tsv` beside its log line and counted by the log gate), and the harvest returns before it deletes anything, so one costs a single poll cycle of freshness and no stored history. New digests `backend 62181d8cf983…` · `poller 6a8739b7fa17…` · `frontend 2f03bdc260f3…`; nginx + mndp-relay retags. |


> **Older releases stay available.** Git tags run `v1.5.558` … `v1.5.770`, the registry is deeper (GHCR `1.5.286` … `1.5.770`, 80 tags per package), and every one of them is cumulative — the image you pin today contains all of them. Pin an older release with `./update.sh 1.5.<N>`, and add `--refresh` if you want its helper scripts re-downloaded.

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
./update.sh 1.5.770         # pin to a version (writes IMAGE_TAG to .env); 1.5.770 DOES need --refresh — `host_facts.sh` and `db_watchdog.sh` moved, the first owe since 1.5.681 (and `db_watchdog.sh` moved again after the tag; see *Installer files*)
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
