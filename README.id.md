<div align="center">

<!-- HEADER BANNER -->
<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=12,20,35&height=220&section=header&text=Kazama%20macOS&fontSize=70&fontColor=ffffff&animation=twinkling&fontAlignY=38&desc=Real%20Mac%20%7C%20SSH%20%2B%20Screen%20Sharing%20over%20Tailscale&descAlignY=58&descSize=19"/>

<!-- TYPING ANIMATION -->
<a href="https://github.com/kazamaofficial-git">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&pause=1000&color=61DAFB&center=true&vCenter=true&random=false&width=650&height=50&lines=Welcome+to+Kazama+macOS+%F0%9F%8D%8E;Hardware+Apple+asli%2C+tanpa+virtual+machine+%F0%9F%92%BB;Akses+privat+lewat+Tailscale+%F0%9F%94%92;Storage+Booster+dengan+batas+waktu+%F0%9F%A7%B9" alt="Typing SVG" />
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

<p align="center">🇬🇧 <a href="README.md">English</a> &nbsp;·&nbsp; 🇮🇩 Bahasa Indonesia</p>

</div>

---

# 💫 Tentang Kazama macOS

- 🍎 **Apa ini**: mesin macOS jarak jauh yang diakses dengan **SSH** dan, secara eksperimental, **Screen Sharing (VNC)** — di **runner macOS GitHub Actions** atau di **Mac milik Anda**
- 🔒 **Privat sejak awal**: akses lewat **Tailscale**; tidak ada port publik yang dibuka
- 🧹 **Storage Booster**: membebaskan ruang disk (`safe` / `deep` / `max`), Chrome dan Xcode dipertahankan secara default, dengan **batas waktu**
- 🔎 **Self-test**: job summary menunjukkan persis pemeriksaan koneksi mana yang gagal
- 🌍 Pesan **English + Indonesia** · 🧩 paket Homebrew opsional
- ⚠️ **Ini sesi Mac jarak jauh, bukan VPS.** Tentang pembuat dan tim: [Kazama.md](Kazama.md)

---

# 🧭 Pilih cara menjalankan

| | **A · GitHub Actions** | **B · Mac milik Anda** |
|---|---|---|
| Hardware | hardware Apple milik GitHub | Mac mini / MacBook / iMac Anda / Mac sewaan |
| Cara | workflow **Kazama macOS (Tailscale)** | `sudo bash scripts/install-macos.sh …` |
| Durasi | maks **6 jam**, semua terhapus setelahnya | permanen — itu mesin Anda |
| Kecepatan | Mac asli | Mac asli |
| Risiko | syarat GitHub (lihat di bawah) | tidak ada |
| Mulai dari | [Actions](#actions) | [Mac sendiri](#own-mac) |

### Kenapa tidak ada mode Railway / Docker / Pterodactyl (seperti Windows dan Linux)

- **Lisensi Apple.** Setahu saya, macOS hanya boleh divirtualisasi di **hardware bermerek Apple**. Menjalankan macOS di QEMU/Docker pada server Linux atau Railway melanggar lisensi itu, jadi proyek ini tidak menyediakan mode tersebut.
- **Railway juga tidak punya KVM**, jadi percobaan teknis pun akan terlalu lambat untuk dipakai.
- Cara sah mendapat Mac di cloud: sewa **Mac asli** (misalnya AWS EC2 Mac atau MacStadium) lalu pakai opsi **B** di sana.

---

# ⚠️ Batasan yang jujur

- **GitHub Actions tidak dimaksudkan untuk ini.** Syarat GitHub membatasi Actions untuk build/test/deploy proyek Anda; memakainya sebagai mesin jarak jauh bisa membuat repo atau akun **disuspend**. Pakai repo privat yang siap dikorbankan — atau pakai opsi **B**.
- **SSH andal; layar tidak dijamin.** Menyalakan Screen Sharing dari command line bisa diblokir aturan privasi macOS: **layar hitam**, *"not permitted on localhost"*, atau tidak ada listener di port 5900 mungkin terjadi. SSH tetap berfungsi.
- **VNC viewer selain milik Apple** butuh *password VNC legacy* (macOS memotongnya jadi **8 karakter**) — aktifkan dengan `vnc_legacy`.
- Bukan VPS: sesi berakhir, data terhapus (Actions).

---

# 🚀 Mulai cepat

<a id="actions"></a>
## ⚙️ A · GitHub Actions

1. Buat repository **privat** dari repo ini.
2. Buat auth key Tailscale (**Reusable** + **Ephemeral**): <https://login.tailscale.com/admin/settings/keys>.
3. **Settings → Secrets and variables → Actions → Secrets:** `MAC_PASSWORD` dan `TAILSCALE_AUTHKEY` (opsional: `AUTHORIZED_KEYS`). Variables dengan nama sama bisa jadi cadangan tetapi **tidak disamarkan**.
4. **Actions → "Kazama macOS (Tailscale)" → Run workflow** → pilih runner.
5. Buka log/summary untuk alamatnya, pastikan Tailscale aktif di perangkat **Anda**, lalu [hubungkan](#connect).

**Urutan kerja workflow:** siapkan user, SSH, dan Screen Sharing → pasang Tailscale → cetak detail koneksi → **jalankan self-test** → tuning opsional → **baru** Storage Booster (Anda sudah bisa terhubung selagi ia bekerja) → jaga sesi tetap hidup (dan Mac tidak tidur) sampai batas waktu, idle timeout, atau Anda membatalkan run.

| Input | Default | Arti |
|---|---|---|
| `macos` | `macos-latest` | `macos-latest` · `macos-26` · `macos-15` · `macos-26-intel` |
| `boost` | `max` | Storage Booster: `off` · `safe` · `deep` · `max` |
| `boost_max_minutes` | `20` | Batas waktu booster; langkah berikutnya dilewati (`0` = tanpa batas) |
| `keep` | `chrome,xcode` | Id katalog yang **tidak** boleh dihapus `max` (lihat `scripts/macos-catalog.conf`) |
| `tune` | `off` | `off` · `light` · `max` — lihat [tuning](#tuning) |
| `desktop` | `true` | Juga aktifkan Screen Sharing (eksperimental) |
| `vnc_legacy` | `false` | Juga atur password VNC legacy (8 karakter pertama `MAC_PASSWORD`) |
| `duration` | `330` | Lama sesi dalam menit, **dihitung sejak awal job** (maks 345) |
| `idle_timeout` | `30` | Berhenti setelah N menit tanpa koneksi SSH/VNC (`0` = tidak pernah) |
| `username` | `runner` | `runner` adalah akun bawaan runner (terbukti berfungsi); nama lain akan dibuat |
| `tailscale_hostname` | `kazama-mac-<run id>` | Nama mesin di tailnet Anda |
| `packages` | — | Paket Homebrew, mis. `jq,wget,cask:google-chrome` |
| `save_files` | `false` | Unggah Desktop + Documents sebagai artifact saat sesi selesai |
| `language` | `en` | `en` atau `id` |

> ℹ️ GitHub memensiunkan image runner `macos-14` pada November 2026, jadi tidak ditawarkan. Label berubah dari waktu ke waktu — jika ada yang hilang, pilih yang lain dari daftar di atas.

<a id="own-mac"></a>
## 🍎 B · Mac milik Anda

```bash
git clone https://github.com/kazamaofficial-git/kazama-macos && cd kazama-macos
sudo bash scripts/install-macos.sh --user kazama --tailscale-authkey tskey-auth-xxxx --booster safe
```

Password ditanyakan secara interaktif (tidak pernah muncul di command line). Installer membuat/memperbarui user, menyalakan **Remote Login (SSH)** dan **Screen Sharing**, bergabung ke Tailscale (opsional), menjalankan tuning dan Storage Booster, lalu mencetak cara terhubung.

| Opsi | Default | Arti |
|---|---|---|
| `--user NAME` | user yang menjalankan `sudo` | Akun yang dibuat / dipakai |
| `--tailscale-authkey KEY` | — | Gabung ke tailnet Anda (hilangkan untuk melewati Tailscale) |
| `--tailscale-hostname NAME` | `kazama-mac` | Nama mesin di tailnet |
| `--booster off\|safe\|deep\|max` | `safe` | Storage Booster |
| `--keep ids` | `chrome,xcode` | Id katalog yang tidak boleh dihapus `max` |
| `--tune off\|light\|max` | `off` | Tuning performa |
| `--desktop true\|false` | `true` | Aktifkan Screen Sharing |
| `--vnc-legacy true\|false` | `false` | Password VNC 8 karakter untuk viewer pihak ketiga |
| `--language en\|id` | `en` | Bahasa pesan |

> Di Mac milik Anda, macOS mungkin meminta persetujuan beberapa hal sekali saja: beri **Terminal** akses *Full Disk Access* (diperlukan untuk menyalakan Remote Login dari command line), atau nyalakan sendiri **System Settings → General → Sharing → Remote Login / Screen Sharing**.

---

<a id="connect"></a>
# 🔌 Hubungkan

1. Jika memakai Tailscale, pastikan aktif di perangkat Anda dan masuk ke **tailnet yang sama**.
2. **SSH** (selalu): `ssh runner@<ip-tailscale>` — password-nya `MAC_PASSWORD`.
3. **Layar** (eksperimental):
   - dari Mac: **Finder → Go → Connect to Server (⌘K)** → `vnc://<ip-tailscale>`
   - dari Windows / Linux / Android / iOS: VNC viewer apa pun (RealVNC, TigerVNC …) ke `<ip-tailscale>:5900` dengan **password VNC legacy** (aktifkan `vnc_legacy`).

---

<a id="booster"></a>
# 🧹 Storage Booster

Membebaskan ruang disk `/` dan menampilkan **ruang kosong sebelum → sesudah** beserta **lama tiap langkah**.

| Mode | Yang dilakukan |
|---|---|
| **safe** | cache user/sistem, log, file sementara, pembersihan Homebrew, cache npm/Gradle/pip, Xcode DerivedData dan device support, Sampah |
| **deep** | *safe* + snapshot lokal Time Machine, sisa update sistem, sleep image, laporan diagnostik |
| **max** | *deep* + **menghapus aplikasi/SDK di [`scripts/macos-catalog.conf`](scripts/macos-catalog.conf)**: Xcode versi lama, simulator/runtime, Android, .NET, Haskell, Miniconda, R, Julia, Mono, Rust, Unity, Edge, Firefox (dan Xcode yang terpilih jika Anda mengeluarkan `xcode` dari `keep`) |

- 🟢 **Google Chrome tidak pernah disentuh**, dan **Xcode yang terpilih dipertahankan** secara default (`keep` = `chrome,xcode`).
- ⏱️ **Batas waktu** (`boost_max_minutes`, default 20): langkah yang akan mulai setelahnya dilewati dan dicantumkan. Katalog diurutkan **hasil terbesar dulu**.
- 🚀 **Hapus paralel** (8 pekerja per folder) untuk pohon folder besar seperti Xcode lama.
- 🧭 Tiap entri hanya jalan bila yang disebutnya benar-benar terpasang, jadi satu katalog cocok untuk semua versi macOS dan runner Apple-silicon maupun Intel.
- `safe` konservatif — hasilnya kecil. Hasil besar datang dari `max`. `deep` / `max` untuk mesin **sekali pakai**.
- Log: `/tmp/kazama/booster.err` (pesan non-fatal) dan tabel di job summary.

<a id="tuning"></a>
# ⚡ Tuning performa

`scripts/tune.sh [off|light|max]` mematikan pekerjaan latar belakang:

| Level | Yang dilakukan |
|---|---|
| `off` | tidak ada |
| `light` | tidak pernah sleep, indexing Spotlight mati, Time Machine mati, update software otomatis mati, gerakan/transparansi dikurangi, tanpa dialog crash reporter, agen analisis foto/media mati |
| `max` | `light` + daemon analytics mati |

---

# 🌱 Konfigurasi

| Secret | Wajib | Keterangan |
|---|---|---|
| `MAC_PASSWORD` | ✅ | Min 8 karakter. Menjadi password user login (`runner` secara default) |
| `TAILSCALE_AUTHKEY` | ✅ | Auth key Tailscale reusable + ephemeral |
| `AUTHORIZED_KEYS` | — | Public key SSH untuk user login |

---

# 🔒 Keamanan

- Utamakan **Tailscale**; jangan pernah membuka port 22/5900 ke internet. Pakai **`MAC_PASSWORD` panjang dan unik**, atau tambahkan SSH key lewat `AUTHORIZED_KEYS`.
- User login adalah **administrator** — perlakukan passwordnya seperti password root.
- Simpan key dan password di **Secrets** GitHub, jangan di repository.
- `deep` / `max`, tuning, dan `vnc_legacy` untuk mesin **sekali pakai**.

---

# 🩺 Pemecahan masalah

| Masalah | Yang dilakukan |
|---|---|
| **SSH: "Permission denied" / tidak bisa terhubung** | Buka job summary → **self-test**: baris `FAIL` pertama adalah penyebabnya. Langkah setup juga mencetak *"Pemeriksaan password 'runner': OK"* — jika tertulis GAGAL, password tidak diterima. Tailscale harus aktif di perangkat **Anda**, tailnet yang sama. |
| Layar hitam lewat VNC | macOS butuh izin *Screen Recording* untuk Screen Sharing. Pakai SSH, atau di Mac milik Anda aktifkan Screen Sharing di System Settings. |
| Tidak ada listener di port 5900 | Screen Sharing lewat command line diblokir aturan privasi macOS (lihat `/tmp/kazama/kickstart.log`). SSH tidak terpengaruh. |
| Booster terlalu lama | Turunkan `boost_max_minutes`, pakai `safe`/`deep`, atau lindungi entri besar dengan `keep`. Kolom **Time** menunjukkan langkah mana yang lambat. |
| `MAC_PASSWORD belum diisi` | Tambahkan di **Settings → Secrets and variables → Actions**. |
| Label runner tidak ditemukan | GitHub memensiunkan image lama (misalnya `macos-14`). Pilih label lain dari daftar. |
| Mac sendiri: Remote Login tidak menyala | Beri Terminal *Full Disk Access*, atau nyalakan **System Settings → General → Sharing → Remote Login**. |

---

# ❓ FAQ

**Kenapa user `runner` secara default?** Itu akun bawaan runner, jadi selalu ada dengan `sudo` tanpa password. Membuat user lain juga bisa, tetapi akun bawaan adalah jalur yang terbukti.

**Kenapa booster berjalan setelah koneksi siap?** Agar Anda bisa langsung terhubung; ia bekerja di latar belakang sesi dan dibatasi `boost_max_minutes`.

**Kenapa tidak ada "RDP" seperti Windows?** macOS tidak punya server RDP. Remote desktop-nya adalah Screen Sharing (VNC), dan SSH adalah jalan masuk yang andal.

**Windows atau Linux?** Lihat [kazama-windows](https://github.com/kazamaofficial-git/kazama-windows) (RDP) dan [railway-ubuntu-ssh](https://github.com/kazamaofficial-git/railway-ubuntu-ssh) (SSH).

---

# 🗂️ Struktur proyek

```text
.
├── Kazama.md                        # tentang Kazama Tech (profil)
├── scripts/
│   ├── lib.sh                       # i18n, logging, secrets, helper (kompatibel bash 3.2)
│   ├── setup-access.sh              # user, SSH (Remote Login), Screen Sharing
│   ├── tunnel-tailscale.sh          # Tailscale
│   ├── show-connection.sh           # detail koneksi (log + job summary)
│   ├── diagnose.sh                  # self-test koneksi
│   ├── booster.sh · macos-catalog.conf   # Storage Booster + katalog yang bisa diedit
│   ├── tune.sh                      # tuning performa
│   ├── keepalive.sh · cleanup.sh · install-packages.sh
│   └── install-macos.sh             # pasang di Mac milik Anda
└── .github/workflows/
    ├── remote.yml                   # workflow macOS (Tailscale)
    └── ci.yml                       # ShellCheck + bash 3.2 di macOS asli
```

---

# 🌐 Lainnya dari Kazama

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

# 💳 Dukungan & Pembayaran (QRIS)

<div align="center">
  <p>Dukung proyek open-source dan layanan Kazama Tech dengan kode QRIS All Payment di bawah ini:</p>
  <br/>
  <img src="https://www.kazamasite.biz.id/images/qris.jpg" alt="Kazama Tech QRIS Payment" width="300px" style="border-radius: 12px; box-shadow: 0px 4px 12px rgba(0,0,0,0.3);"/>
  <br/><br/>
  <p><i>Scan dengan GoPay, OVO, Dana, ShopeePay, LinkAja, atau aplikasi mobile banking pilihan Anda.</i></p>
</div>

---

# 📄 Lisensi

MIT — lihat [LICENSE](LICENSE).

---

<div align="center">

### 👁️ Jumlah Pengunjung

[![Profile Views](https://komarev.com/ghpvc/?username=kazamaofficial-git&icon=0&color=0077B5&style=for-the-badge)](https://github.com/kazamaofficial-git)

<br/>

<sub><i>Dibuat dengan bangga, penuh semangat & kode — <b>Kazama Tech</b> ⚡ · <a href="https://github.com/kazamaofficial-git/kazama-macos">Repository</a></i></sub>

</div>
