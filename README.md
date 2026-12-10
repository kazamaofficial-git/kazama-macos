<div align="center">

<!-- HEADER BANNER -->
<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=12,20,35&height=220&section=header&text=Kazama%20macOS&fontSize=70&fontColor=ffffff&animation=twinkling&fontAlignY=38&desc=Real%20Mac%20%7C%20SSH%20%2B%20Screen%20Sharing%20over%20Tailscale&descAlignY=58&descSize=19"/>

<!-- TYPING ANIMATION -->
<a href="https://github.com/kazamaofficial-git">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&pause=1000&color=61DAFB&center=true&vCenter=true&random=false&width=650&height=50&lines=Welcome+to+Kazama+macOS+%F0%9F%8D%8E;Real+Apple+hardware%2C+no+virtual+machine+%F0%9F%92%BB;Private+access+over+Tailscale+%F0%9F%94%92;Storage+Booster+with+a+time+limit+%F0%9F%A7%B9" alt="Typing SVG" />
</a>

<br/><br/>

<!-- SOCIAL BADGES -->
<p align="center">
  <a href="https://www.kazamasite.biz.id" target="_blank">
    <img src="https://img.shields.io/badge/🌐_Website-4285F4?style=for-the-badge&logoColor=white" alt="Website"/>
  </a>
  <a href="https://www.instagram.com/kazamaofficial.ig" target="_blank">
    <img src="https://img.shields.io/badge/Instagram-E4405F?style=for-the-badge&logo=instagram&logoColor=white" alt="Instagram"/>
  </a>
  <a href="https://t.me/DhilzzKZ" target="_blank">
    <img src="https://img.shields.io/badge/Telegram-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram"/>
  </a>
  <a href="https://t.me/kazamachannel" target="_blank">
    <img src="https://img.shields.io/badge/Channel-Updates-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white" alt="Channel"/>
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%20%7C%2015-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS"/>
  <img src="https://img.shields.io/badge/access-SSH%20%2B%20VNC-6366f1?style=for-the-badge" alt="SSH + VNC"/>
  <img src="https://img.shields.io/badge/Tailscale-private-242424?style=for-the-badge&logo=tailscale&logoColor=white" alt="Tailscale"/>
  <img src="https://img.shields.io/badge/license-MIT-blue?style=for-the-badge" alt="MIT License"/>
</p>

<p align="center">🇬🇧 English &nbsp;·&nbsp; 🇮🇩 <a href="README.id.md">Bahasa Indonesia</a></p>

</div>

---

# 💫 About Kazama macOS

- 🍎 **What it is**: a remote macOS machine you reach with **SSH** and, experimentally, **Screen Sharing (VNC)** — on a **GitHub Actions macOS runner** or on **a Mac you own**
- 🔒 **Private by design**: access goes through **Tailscale**; no public port is opened
- 🧹 **Storage Booster**: frees disk space (`safe` / `deep` / `max`), keeps Chrome and Xcode by default, and has a **time limit**
- 🔎 **Self-test**: the job summary shows exactly which connection check failed
- 🌍 **English + Indonesian** messages · 🧩 optional Homebrew packages
- ⚠️ **This is a remote Mac session, not a VPS.** About the author and the team: [Kazama.md](Kazama.md)

---

# 🧭 Pick your way to run it

| | **A · GitHub Actions** | **B · A Mac you own** |
|---|---|---|
| Hardware | Apple hardware hosted by GitHub | your Mac mini / MacBook / iMac / a rented Mac |
| How | workflow **Kazama macOS (Tailscale)** | `sudo bash scripts/install-macos.sh …` |
| Lasts | max **6 h**, everything wiped after | permanent — it is your machine |
| Speed | real Mac | real Mac |
| Risk | GitHub's terms (see below) | none |
| Start here | [Actions](#actions) | [Own Mac](#own-mac) |

### Why there is no Railway / Docker / Pterodactyl mode (unlike Windows and Linux)

- **Apple's license.** As far as I know, macOS may only be virtualized on **Apple-branded hardware**. Running macOS in QEMU/Docker on a Linux server or on Railway breaks that license, so this project does not ship such a mode.
- **Railway has no KVM** either, so even a technical attempt would be unusably slow.
- Legit ways to get a Mac in the cloud: rent **real Macs** (for example AWS EC2 Mac or MacStadium) and use option **B** on them.

---

# ⚠️ Honest limits

- **GitHub Actions is not meant for this.** GitHub's terms limit Actions to building/testing/deploying your project; using it as a remote machine can get the repository or account **suspended**. Use a private repo you can afford to lose — or use option **B**.
- **SSH is reliable; the screen is not guaranteed.** Starting Screen Sharing from the command line can be blocked by macOS privacy rules: a **black screen**, *"not permitted on localhost"* or no listener on port 5900 is possible. SSH keeps working.
- **VNC viewers other than Apple's own** need the *legacy VNC password* (macOS truncates it to **8 characters**) — enable it with `vnc_legacy`.
- Not a VPS: sessions end, data is erased (Actions).

---

# 🚀 Quick start

<a id="actions"></a>
## ⚙️ A · GitHub Actions

1. Create a **private** repository from this one.
2. Create a Tailscale auth key (**Reusable** + **Ephemeral**): <https://login.tailscale.com/admin/settings/keys>.
3. **Settings → Secrets and variables → Actions → Secrets:** `MAC_PASSWORD` and `TAILSCALE_AUTHKEY` (optional: `AUTHORIZED_KEYS`). Variables with the same names work as a fallback but are **not masked**.
4. **Actions → "Kazama macOS (Tailscale)" → Run workflow** → pick the runner.
5. Open the log/summary for the address, make sure Tailscale runs on **your** device, then [connect](#connect).

**What the workflow does, in this order:** set up the user, SSH and Screen Sharing → install Tailscale → print the connection details → **run the self-test** → optional tuning → **then** the Storage Booster (you can already connect while it works) → keep the session alive (and the Mac awake) until the time limit, an idle timeout or you cancel the run.

| Input | Default | Meaning |
|---|---|---|
| `macos` | `macos-latest` | `macos-latest` · `macos-26` · `macos-15` · `macos-26-intel` |
| `boost` | `max` | Storage Booster: `off` · `safe` · `deep` · `max` |
| `boost_max_minutes` | `20` | Booster time limit; later steps are skipped (`0` = unlimited) |
| `keep` | `chrome,xcode` | Catalog ids `max` must **not** remove (see `scripts/macos-catalog.conf`) |
| `tune` | `off` | `off` · `light` · `max` — see [tuning](#tuning) |
| `desktop` | `true` | Also enable Screen Sharing (experimental) |
| `vnc_legacy` | `false` | Also set a legacy VNC password (first 8 characters of `MAC_PASSWORD`) |
| `duration` | `330` | Session length in minutes, **counted from the start of the job** (max 345) |
| `idle_timeout` | `30` | Stop after N minutes without an SSH/VNC connection (`0` = never) |
| `username` | `runner` | `runner` is the runner's built-in account (known to work); any other name is created |
| `tailscale_hostname` | `kazama-mac-<run id>` | Machine name in your tailnet |
| `packages` | — | Homebrew packages, e.g. `jq,wget,cask:google-chrome` |
| `save_files` | `false` | Upload Desktop + Documents as an artifact when the session ends |
| `language` | `en` | `en` or `id` |

> ℹ️ GitHub retired the `macos-14` runner image in November 2026, so it is not offered. Labels change over time — if one disappears, pick another from the list above.

<a id="own-mac"></a>
## 🍎 B · A Mac you own

```bash
git clone https://github.com/kazamaofficial-git/kazama-macos && cd kazama-macos
sudo bash scripts/install-macos.sh --user kazama --tailscale-authkey tskey-auth-xxxx --booster safe
```

The password is asked interactively (it never appears on the command line). The installer creates/updates the user, turns on **Remote Login (SSH)** and **Screen Sharing**, joins Tailscale (optional), runs the tuning and the Storage Booster, and prints how to connect.

| Option | Default | Meaning |
|---|---|---|
| `--user NAME` | the user who ran `sudo` | Account to create / use |
| `--tailscale-authkey KEY` | — | Join your tailnet (omit to skip Tailscale) |
| `--tailscale-hostname NAME` | `kazama-mac` | Machine name in the tailnet |
| `--booster off\|safe\|deep\|max` | `safe` | Storage Booster |
| `--keep ids` | `chrome,xcode` | Catalog ids `max` must not remove |
| `--tune off\|light\|max` | `off` | Performance tuning |
| `--desktop true\|false` | `true` | Enable Screen Sharing |
| `--vnc-legacy true\|false` | `false` | 8-character VNC password for third-party viewers |
| `--language en\|id` | `en` | Message language |

> On a Mac you own, macOS may ask you to approve a few things once: give **Terminal** *Full Disk Access* (needed to switch on Remote Login from the command line), or simply turn on **System Settings → General → Sharing → Remote Login / Screen Sharing** yourself.

---

<a id="connect"></a>
# 🔌 Connect

1. If you use Tailscale, make sure it is running on your device and signed in to the **same tailnet**.
2. **SSH** (always): `ssh runner@<tailscale-ip>` — the password is `MAC_PASSWORD`.
3. **Screen** (experimental):
   - from a Mac: **Finder → Go → Connect to Server (⌘K)** → `vnc://<tailscale-ip>`
   - from Windows / Linux / Android / iOS: any VNC viewer (RealVNC, TigerVNC …) at `<tailscale-ip>:5900` with the **legacy VNC password** (turn on `vnc_legacy`).

---

<a id="booster"></a>
# 🧹 Storage Booster

Frees disk space on `/` and prints **free space before → after** with the **time each step took**.

| Mode | What it does |
|---|---|
| **safe** | user/system caches, logs, temp files, Homebrew cleanup, npm/Gradle/pip caches, Xcode DerivedData and device support, Trash |
| **deep** | *safe* + Time Machine local snapshots, system-update leftovers, sleep image, diagnostic reports |
| **max** | *deep* + **removes the apps/SDKs in [`scripts/macos-catalog.conf`](scripts/macos-catalog.conf)**: older Xcode versions, simulators/runtimes, Android, .NET, Haskell, Miniconda, R, Julia, Mono, Rust, Unity, Edge, Firefox (and the selected Xcode if you take `xcode` out of `keep`) |

- 🟢 **Google Chrome is never touched**, and the **selected Xcode is kept** by default (`keep` = `chrome,xcode`).
- ⏱️ **Time limit** (`boost_max_minutes`, default 20): steps that would start after it are skipped and listed. The catalog is ordered **biggest gain first**.
- 🚀 **Parallel deletes** (8 workers per folder) for the huge trees such as old Xcodes.
- 🧭 Each entry only runs when something it names is really installed, so one catalog fits every macOS version and both Apple-silicon and Intel runners.
- `safe` is conservative — expect a small gain. The big wins come from `max`. `deep` / `max` are for **disposable** machines.
- Log: `/tmp/kazama/booster.err` (non-fatal messages) and the job summary table.

<a id="tuning"></a>
# ⚡ Performance tuning

`scripts/tune.sh [off|light|max]` switches off background work:

| Level | What it does |
|---|---|
| `off` | nothing |
| `light` | never sleep, Spotlight indexing off, Time Machine off, automatic software updates off, reduced motion/transparency, no crash-reporter dialogs, photo/media analysis agents off |
| `max` | `light` + the analytics daemon off |

---

# 🌱 Configuration

| Secret | Required | Description |
|---|---|---|
| `MAC_PASSWORD` | ✅ | 8+ characters. Becomes the password of the login user (`runner` by default) |
| `TAILSCALE_AUTHKEY` | ✅ | Reusable + ephemeral Tailscale auth key |
| `AUTHORIZED_KEYS` | — | Public SSH key(s) for the login user |

---

# 🔒 Security

- Prefer **Tailscale**; never expose ports 22/5900 to the internet. Use a **long, unique `MAC_PASSWORD`**, or add an SSH key with `AUTHORIZED_KEYS`.
- The login user is an **administrator** — treat the password like a root password.
- Keep keys and passwords in GitHub **Secrets**, never in the repository.
- `deep` / `max`, tuning and `vnc_legacy` are for **disposable** machines.

---

# 🩺 Troubleshooting

| Problem | What to do |
|---|---|
| **SSH: "Permission denied" / cannot connect** | Open the job summary → **self-test**: the first `FAIL` line is the cause. The setup step also prints *"Password check for 'runner': OK"* — if it says FAILED the password was not accepted. Tailscale must run on **your** device, same tailnet. |
| Black screen over VNC | macOS needs the *Screen Recording* permission for Screen Sharing. Use SSH, or on a Mac you own enable Screen Sharing in System Settings. |
| No listener on port 5900 | Command-line Screen Sharing was blocked by macOS privacy rules (see `/tmp/kazama/kickstart.log`). SSH is unaffected. |
| Booster takes too long | Lower `boost_max_minutes`, use `safe`/`deep`, or protect big entries with `keep`. The **Time** column shows which step was slow. |
| `MAC_PASSWORD is missing` | Add it under **Settings → Secrets and variables → Actions**. |
| Runner label not found | GitHub retires old images (for example `macos-14`). Pick another label from the list. |
| Own Mac: Remote Login did not turn on | Give Terminal *Full Disk Access*, or enable **System Settings → General → Sharing → Remote Login**. |

---

# ❓ FAQ

**Why the user `runner` by default?** It is the runner's built-in account, so it always exists with passwordless `sudo`. Creating other users works too, but the built-in one is the known-good path.

**Why does the booster run after the connection is ready?** So you can connect immediately; it works in the background of your session and is capped by `boost_max_minutes`.

**Why no Windows-style "RDP"?** macOS has no RDP server. Its remote desktop is Screen Sharing (VNC), and SSH is the dependable way in.

**Windows or Linux?** See [kazama-windows](https://github.com/kazamaofficial-git/kazama-windows) (RDP) and [railway-ubuntu-ssh](https://github.com/kazamaofficial-git/railway-ubuntu-ssh) (SSH).

---

# 🗂️ Project structure

```text
.
├── Kazama.md                        # about Kazama Tech (profile)
├── scripts/
│   ├── lib.sh                       # i18n, logging, secrets, helpers (bash 3.2 compatible)
│   ├── setup-access.sh              # user, SSH (Remote Login), Screen Sharing
│   ├── tunnel-tailscale.sh          # Tailscale
│   ├── show-connection.sh           # connection details (log + job summary)
│   ├── diagnose.sh                  # connection self-test
│   ├── booster.sh · macos-catalog.conf   # Storage Booster + editable catalog
│   ├── tune.sh                      # performance tuning
│   ├── keepalive.sh · cleanup.sh · install-packages.sh
│   └── install-macos.sh             # install on a Mac you own
└── .github/workflows/
    ├── remote.yml                   # the macOS workflow (Tailscale)
    └── ci.yml                       # ShellCheck + bash 3.2 on real macOS
```

---

# 🌐 More from Kazama

<p align="center">
  <a href="https://github.com/kazamaofficial-git/kazama-windows">
    <img src="https://github-readme-stats.shion.dev/api/pin/?username=kazamaofficial-git&repo=kazama-windows&theme=tokyonight&hide_border=false" alt="Kazama Windows" />
  </a>
  &nbsp;&nbsp;
  <a href="https://github.com/kazamaofficial-git/railway-ubuntu-ssh">
    <img src="https://github-readme-stats.shion.dev/api/pin/?username=kazamaofficial-git&repo=railway-ubuntu-ssh&theme=tokyonight&hide_border=false" alt="Kazama Ubuntu SSH" />
  </a>
</p>

---

# 💳 Support & Payments (QRIS)

<div align="center">
  <p>Support the open-source projects and services of Kazama Tech with the QRIS All Payment code below:</p>
  <br/>
  <img src="https://www.kazamasite.biz.id/images/qris.jpg" alt="Kazama Tech QRIS Payment" width="300px" style="border-radius: 12px; box-shadow: 0px 4px 12px rgba(0,0,0,0.3);"/>
  <br/><br/>
  <p><i>Scan with GoPay, OVO, Dana, ShopeePay, LinkAja or the mobile banking app of your choice.</i></p>
</div>

---

# 📄 License

MIT — see [LICENSE](LICENSE).

---

<div align="center">

### 👁️ Visitor Count

[![Profile Views](https://komarev.com/ghpvc/?username=kazamaofficial-git&icon=0&color=0077B5&style=for-the-badge)](https://github.com/kazamaofficial-git)

<br/>

<sub><i>Proudly crafted with passion & code — <b>Kazama Tech</b> ⚡ · <a href="https://github.com/kazamaofficial-git/kazama-macos">Repository</a></i></sub>

</div>
