# mt-centrallog Lite

Self-hosted MikroTik central logging with rule-based threat detection, auto block/unblock, an MNDP network map with switch-port locate and MAC→IP/VLAN host lookup, one-click device WebFig console, device backup/restore (binary and reset-first `.rsc`), per-AP wireless client monitoring, and Telegram + email alerting. Docker Compose, SQLite, single-node.


**Current release: `1.5.800`** — pushed 2026-12-26. **Eleven releases at once:** `1.5.790`–`1.5.799` were never published on their own — two of them were built AND RUN on the portable box (`1.5.793`, `1.5.796`), the rest moved the tree between builds (`1.5.791` and `1.5.792` were built, gated and tagged but never started; `1.5.790`, `1.5.794`, `1.5.795`, `1.5.797`, `1.5.798` and `1.5.799` never earned an image of their own) — so this publish carries all eleven in one set of images beside `1.5.800` — the app completing its own database recovery and refusing a restore it cannot undo, an Admin page that restores in ONE place, a recovery card that reads the database the box is actually using, an unmanaged board that states why it refused and lists every attempt it made, the TP-Link harvest asking each board the page that board actually speaks, and a collector that can be stopped from the moment it starts rather than only after it has booted. Everything from `1.5.789` and back is still inside these images — that release is the second row of the table below. Pin it with `./update.sh 1.5.800` — **no `--refresh` is owed by this release**: a per-file md5 diff of the twelve installer files against what this repo had already published reads **12 files / 12 files, 12 identical, 0 differing** (see *Installer files* below).


- **The collector can be stopped from the moment it starts, not only after it has booted (`1.5.800`).** Its shutdown handlers used to be installed after the database is opened and validated, the detection rules seeded and the risk scores recomputed — 158 seconds on the main site, almost all of it SQLite's own integrity check over a 3.4 GB file, which measured 409 seconds when that file was not already in cache. Because the collector is the first process inside its container, a stop sent during that window was not something it could hear at all: one such stop ran the full 180 seconds of its grace, was killed, and left no line in its log. The handlers are installed first now, and an interrupted validation is aborted cleanly — the boot that followed one re-ran `database.boot_integrity ok=true` over the same 806 MB database, so stopping a start-up costs nothing.
- **Stopping the collector no longer makes it wait for its own clock (`1.5.799`).** The service re-reads the device list every 120 seconds, and until now a shutdown could not interrupt that wait: measured on real deploys, the process closed its device sessions and its database in 5.1 s on one box and 0.93 s on another, then sat until the NEXT cycle boundary — **48.1 s, 43.3 s and 100.4 s after its own `database.closed` line** — and was force-killed (`Exited (137)`) whenever the grace was shorter than the wait. The stop now releases the wait itself, and the loop states why it left and how long it took (`poller_manager.loop_exited`, `stop_to_exit_ms`). On the portable box the running-phase stop ran **1.911 s** and a stop sent 0.4 s into a boot ran **0.485 s**.
- **A box that keeps its database in memory now says why the collector does not copy it (`1.5.798`).** On a `RAMDISK_ENABLED=true` box the poller deliberately does NOT flush `/ramdisk` back to disk — only the backend owns that copy, because two processes writing the same file corrupts it — and the line stating the abstention never appeared: it asked for a logger the file had only created inside other functions, so the abstention raised `NameError` instead of recording it and surfaced only when the process shut down. It now appears in the collector's own log as `ramdisk.sync_loop_disabled`.
- **A board that refuses now says why, and lists every attempt it made and what each one cost (`1.5.794`, `1.5.795`).** When an unmanaged board's web login refuses, the log line and the device record carry the board's OWN answer — its error code, its message and the login path that replied — where before the harvest only said `read_failed`. That is what made a real fault readable: 19 of the 21 refusals in one window came from a single board (`TL-SG108E 6.0`, 2021 firmware), and with no reason on the line a timeout theory had to be tested and dismissed first — 12 probe cycles answered in 5.67–5.73 s, identical at the shipped 8 s budget and at 25 s. A failed web read now lists the whole attempt sequence — the transport question, the HTTPS proof it earned, the login POST, the identity pages — each named with its transport, how it ended and how long it took, up to 16 attempts with an exact total. The alarm bar itself did NOT move: the family stays at 6/day.
- **The unmanaged switch is asked only the page it actually speaks (`1.5.796`, `1.5.797`).** Eight boards (`ES220GP 1.0`) answered their own status page in 44–98 ms and then each spent ≈15.8 s failing a page that model does not serve — **≈126 s of a 168–266 s web read, on every pass** — and three `TL-SG108E 6.0` boards paid 5.1–6.8 s the same way. The harvest now asks the page that belongs to the dialect the board itself named in its login answer, so a board is asked ONE identity page instead of three. **Which dialect a board is filed under did not change on any board this site has:** a board that answers nothing on the first page is still asked the second, and a page that answers without stating any identity is still no opinion.
- **The box recovers its own database, and a database that arrived from elsewhere says what it is missing (`1.5.790`).** The new Recovery & transfer card restores a backup the box already holds and the app does the whole recovery before it restarts anything: verify, copy what it is replacing, stage, catch the schema up to THIS build's migration list, reconcile vendor profiles and their MIB text, then restart. Every backup is graded with the server's own verdict (**verified**, **not scanned** — a file above the integrity cap is never claimed good — **unreadable**, **empty**, **too small**) beside its size, age, device count, log rows and how many migrations behind this build it sits. **A recovery that cannot first copy the current database refuses:** on a ramdisk box the copy is of the disk file, so the sync's own answer gates it, and an operator's opt-out is logged and audited.
- **One place to restore a database, and the card reads the database the box is actually using (`1.5.791`, `1.5.792`, `1.5.793`).** The duplicate Restore card and the backup list inside *Backup* are gone — the Recovery & transfer card is now the ONLY place a restore is done and the ONLY place this box's backup files are listed, every row carrying its own Restore and its own delete, with one file picker under the list for a database you copied onto the box. The schema line counts the migrations THIS build's registry names and reports a ledger row it does not name BY NAME (the card had read "109 of 108 migrations applied" because the ledger still carried a bare `68` beside the registry's `068_capsman_registrations_rates`); a failed recovery read no longer takes the restore controls off the page; and on a ramdisk box the live numbers come from the running database while the disk copy is named with how old it is — that age is the data that exists only in memory, i.e. what a ramdisk loss costs (measured on a live box: 1,594,875 log rows on disk against 1,580,899 in the running file).
- **Built, gated and published on the portable box.** The build tree was proven md5-equal to the source — **571 shared files, 1 differing (`PUBLISH.md`, a docs file no image bakes), no one-sided name** — and the images were built there (`./build.sh backend poller frontend`, 55 s). Against the stack that build ran: `deploy_smoke --edition lite` **ALL GREEN 1,115 PASS / 0 FAIL** and `log_sweep --edition lite` **312 checks / 11 WARN / 0 FAIL / 0 ERROR**, with the stop fix measured twice on the live box (running-phase **1.911 s**, mid-boot **0.485 s**) before this publish.


**This repository installs the Lite edition only.** The same slices reached the **Full** edition as its own releases — `1.5.892` … `1.5.902`, each Full changelog bullet titled word for word like this release's — and the Full production box runs `1.5.902`. Full is not installable from here.


**What each version changed is one row in the table at the bottom of this page — the five most recent Lite releases.** Older releases are still downloadable: git tags run `v1.5.558` … `v1.5.800` and the registry is deeper (`1.5.286` … `1.5.800`, **88 tags per package**), so any of them can be pinned with `./update.sh 1.5.<N>`.


Everything published earlier is still in this build; each row builds on the ones above it.

**Images** — GHCR `:latest` == `1.5.800` on all five packages, each `:1.5.800` proven equal to its `:latest` by manifest digest read anonymously (**88 tags per package**): the digests this publish moves are `backend 497a3d9affce…` · `poller 95d8c4b4902b…` · `frontend 9250f9725af2…`, while `nginx 3412cd7dfba3…` and `mndp-relay 78a9e605228a…` answer the identical digests they carried at `1.5.781` — true retags, proven by content read INSIDE each image. The backend image is the one this tree was already running (built for `1.5.793`, not rebuilt for `1.5.800`, because no `lite/backend` file moved after it): **all 104 Python files it carries are md5-identical to the source tree today**, including the four this batch's recovery work touched (`app/db/database.py`, `app/db/manager.py`, `app/routers/db_admin.py`, `app/services/recovery.py`). For nginx, `/etc/nginx/conf.d/default.conf` `8ce0a70c04ed…` equals `nginx/nginx.conf` and `/entrypoint.sh` `f1bf872790b2…` equals `nginx/entrypoint.sh`; for mndp-relay, `/app/app.py` `d7d242bf1efd…` equals `mndp-relay/app.py`.


**Installer files** — `install.sh`, `update.sh` and `docker-compose.yml` last moved at `1.5.666`. Measured for this release, against what this repo had already published, BEFORE anything was copied in: **12 files / 12 files, 12 identical, 0 differing** — this release changes no helper script and no compose file, and the only file this publish rewrites here is `README.md`, which `update.sh` never re-downloads. `update.sh --refresh` re-fetches `docker-compose.yml`, `update-mndp.sh`, `host_facts.sh`, `db_watchdog.sh`, `recover_db.sh` and `watchdog-cron.sh` — all six already byte-identical to what your box holds — so **`1.5.800` owes no `--refresh`**.


**Previous releases, in short:**

| Version | What it fixed |
|---|---|
| `1.5.800` | **Eleven releases at once: the box finishes its own database recovery, the collector can be stopped the moment it starts, and an unmanaged board is asked only the pages it speaks.** `1.5.790`–`1.5.799` were never published on their own: `1.5.793` and `1.5.796` were built and run on the portable box, `1.5.791` and `1.5.792` were built, gated and tagged but never started, and the other six never earned an image — this publish carries all of them in one build. *The app completes a DB restore from a backup the box already holds* — verify, copy what it replaces, stage, catch the schema up to this build's migration list, reconcile vendor profiles and their MIB text, then restart — and it **refuses a restore it cannot first undo**; *the Admin page restores in one place*, every backup row graded with the server's own verdict, the card reading the running database on a ramdisk box and naming the disk copy's age; *the collector installs its shutdown handlers before a 158-second start-up* and its stop releases the 120-second device-refresh wait it used to sit through (48.1 / 43.3 / 100.4 s after its own `database.closed` line), stating `stop_to_exit_ms` on the way out; *a refused board states its own error code, message and login path, and lists every attempt it made with its cost*; *the TP-Link harvest asks the page the board's own login answer named* (≈126 s of one web read was a dialect those boards do not serve); *a ramdisk box logs why the poller never copies the database*. Digests `backend 497a3d9affce…` · `poller 95d8c4b4902b…` · `frontend 9250f9725af2…`; nginx + mndp-relay are true retags. **No `--refresh` is owed** (12 installer files measured, 12 identical). |
| `1.5.789` | **Eight releases at once: this box can read the switches it could only see, its timeline prunes itself, and a brand is a label now — never a licence to skip a read.** `1.5.782`–`1.5.788` were built and deployed on the portable box without a publish of their own, so this publish carries them. *The unmanaged-switch harvest is wired into this edition* — the SNMP walk, the TP-Link web reader and the SwOS (RB260GS / RB260GSP) reader are byte-identical copies here now, armed through `.env` keys and the `snmp_settings` row because Lite ships no SNMP admin page, and every harvest is READ-ONLY; *the Network Map timeline prunes from the stored rows every cycle* instead of after a capture count no box is guaranteed to reach (measured: 471 of 653 stored timelines past the box's own 14-day rule); *stated cables are listed, edited and removed from one panel*, offering only the far ends the payload's own edges name; *discovery says which devices a box merely hears* (`monitoredNetworks` / `foreign` / `boxLan`); *a quiet site says so instead of storing a frame* — the change test was being fed a clock value; *a rejected proposal holds its log group* and its Thai label names the group; *the vendor registry names 30 popular switch brands* and says which of them this box has a reader for, with ten brands' own MIB text shipped so a profile needs no upload. Two migrations ride along (`107_snmp_vendor_profiles`, `108_snmp_device_web_liveness`), applied by the backend start on a disk-mode Lite box. |
| `1.5.781` | **Three releases at once: a hand-drawn cable can no longer be drawn twice, and the Thai spells one counter one way.** `1.5.779` and `1.5.780` were built and deployed on the portable box without a publish of their own, so this publish carries them. *One drawn cable draws one line, on the map and in the replay* — a stated link stores the node ids of the screen that drew it, so the same cable drawn twice, or re-drawn after its board was re-registered under a different id, arrived as two links on two node pairs and every pair-keyed check read them as two cables, which is why Network History showed an uplink the map did not; stated cables are now compared on IDENTITY (managed id / MAC / host, either orientation) at the save (refused and audited `manual_link_dropped_duplicate`), at the render, and at the graph build that feeds the replay. *A duplicate uplink is refused the moment you draw it* — the identity question is asked before an edge exists, so the line never appears and an amber notice names the cable that owns the pair; cables to two different devices are untouched. *The Thai UI spells 'error counter' one way now* — `reports.hwChangesTitle` / `hwChangesEmpty` joined 11 catalog strings that already used the Thai word for error instead of a transliteration. Built and deployed on the portable box (535 shared files, 0 differences; `build.sh backend frontend` 48 s); proof on that box's own data: its 1 stated cable draws once and its redraw gesture is refused, against 4,752 other board-pair gestures allowed / 0 falsely refused. New digests `backend e85d2dfe21a6…` · `frontend f6c0cc6d5d82…`; `poller 9b9d5c92eee0…` + `nginx 3412cd7dfba3…` + `mndp-relay 78a9e605228a…` true retags; bundle `index-DnWuK3ub.js`; `deploy_smoke` **ALL GREEN 935 PASS**, `log_sweep` **310 / 7 WARN / 0 FAIL / 0 ERROR**. No migration ships. (#47 #322.) **No `--refresh` is owed by this release** (12 installer files measured, 12 identical, 0 differing). |
| `1.5.778` | **Three releases at once: the Hardware risk page gained an uptime ranking and a paged ledger, and the map stopped blaming itself.** `1.5.776` and `1.5.777` were built and deployed on the portable box without images of their own, so this publish carries them. *The uptime report, from the counters the devices already state* — Admin ▸ Hardware risk ranks the fleet least-stable-first over a fixed 30-day window, with the boot moment each device's newest health sample implies, the ↑/↓ toggle, a SITE filter and its own PDF section; on this edition the router half is live and the switch half is empty, because Lite ships no SNMP harvest. *The counter-change ledger pages like the rankings do* — 25 stored steps per page by default, 25 / 50 / 100 / 200 offered, and the footer names its unit "counter changes" because a row is one port's movement. *The map's stated-cable summary stops filing itself as a fault* — the summary passed the same counter twice, the call raised, and the pass's own `except` filed `topology.stated_cable_error` (3 records in 24 h, no summary); both branches now pass the counter dict once, so the fault event is gone and a summary states every counter the rule publishes. Applies migration `105` (`snmp_devices.site`) at the backend's own startup — no manual step. New digests `backend a33b25e8a99e…` · `poller 9b9d5c92eee0…` · `frontend f9460e0ca955…`; `nginx 3412cd7dfba3…` + `mndp-relay 78a9e605228a…` true retags; bundle `index--bBHzDTa.js`; `deploy_smoke` **ALL GREEN 929 PASS**, `log_sweep` **310 / 10 WARN / 0 FAIL / 0 ERROR**. (#318 #319 #320.) **No `--refresh` is owed by this release** (12 installer files measured, 12 identical, 0 differing). |
| `1.5.775` | **Two map fixes.** *A board drawn on a node that already existed now carries the address it was registered at* — three unmanaged CCTV boards drawn under their own registered MAC were merged into an existing node by a branch that stamped the SNMP flag and uplink port but never the row's address, so their cards printed `Router-` with no IP and no subnet; every Pass 1 branch now publishes the same fields. *Network History replays a device's uplinks the way the map draws them* — each frame now carries its own `chips` (`id`, `uplinkPorts`, `portLinkKinds`, `loopSuspect`) read out of the stored graph, the replay's cards draw the map's port-chip row from THAT instead of from today's map, and the chip table lives in one module both pages import. `1.5.774` (the replay fix) was never published on its own, so it rides in these images. Built and deployed on the portable box: gate **ALL GREEN 913 PASS**, log gate **311 checks / 9 WARN / 0 FAIL / 0 ERROR**, no migration. (#317 #316.) |




> **Older releases stay available.** Git tags run `v1.5.558` … `v1.5.800`, the registry is deeper (GHCR `1.5.286` … `1.5.800`, 88 tags per package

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
./update.sh 1.5.800             # pin to a version (writes IMAGE_TAG to .env); 1.5.800 owes NO --refresh of its own — its installer diff is 12 files / 12 files, 12 identical, 0 differing
./update.sh 1.5.800 --refresh   # worth running only if your box pinned `1.5.770` and never ran `--refresh`: that release owed one for `host_facts.sh` + `db_watchdog.sh` (the first owe since 1.5.681), and `db_watchdog.sh` moved again after that tag — see *Installer files*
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
