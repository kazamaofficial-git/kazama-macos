# Perbaikan Kazama macOS

Salin 3 file ini ke repo, timpa yang lama (struktur folder sama):

- scripts/setup-access.sh
- scripts/show-connection.sh
- .github/workflows/remote.yml

Yang berubah:
1. Ganti password 'runner' dicoba 4 cara + diverifikasi (dscl -authonly). Kalau macOS tetap menolak,
   otomatis buat user baru 'kazama' (password = MAC_PASSWORD) dan semua step berikutnya memakai user itu.
2. vnc_legacy default sekarang ON. Aplikasi VNC di HP tidak bisa login memakai username+password macOS;
   mereka butuh password VNC legacy (8 karakter pertama MAC_PASSWORD).
3. Ringkasan job sekarang menampilkan port VNC 5900, username aktual, dan cara isi password VNC.
