# LaundryFlow: Smart Laundry Management System (Mobile)

Aplikasi mobile Flutter & Dart offline untuk pengelolaan operasional **Syaqil Laundry Ekspress** (Jl. Empat Lima, Balai Gadang, Kec. Koto Tangah, Kota Padang) menggunakan SQLite lokal (`syaqil_laundry.db`).

## Fitur Utama
1. **Login & RBAC (`Owner / Admin` & `Kasir`):** Pembatasan akses menu berdasarkan peran.
2. **Beranda Antrean & Pencarian Nota:** Daftar pesanan aktif, pencarian nama pelanggan/kode nota, serta filter (`Semua`, `Proses`, `Siap`, `Belum Lunas`).
3. **Buat Order Baru & Kalkulator Otomatis:** Input data pelanggan, pilihan layanan dinamis, stepper berat/jumlah, metode pembayaran (`Bayar Nanti`, `Tunai` dengan hitung kembalian, `QRIS`), serta estimasi selesai otomatis.
4. **Detail Nota Digital & WhatsApp:** Progres 4 tahap (`Antri` → `Dicuci` → `Disetrika` → `Siap Ambil` → `Selesai`), tombol `Tandai Lunas`, pratinjau pesan nota, dan kirim tautan `wa.me`.
5. **Riwayat Transaksi:** Arsip order selesai dengan filter `Hari Ini`, `7 Hari`, dan `Bulan Ini`.
6. **Laporan & Kelola Tarif (Khusus Owner):** Rekap kas masuk lunas, jumlah order, piutang belum lunas, dan ubah tarif layanan.

## Akun Demo Offline
- **Owner / Admin (`Desi Gusrianita`):** `owner.desi` / `123456`
- **Kasir (`Karyawan`):** `kasir.outlet1` / `123456`

## Menjalankan & Menguji
```bash
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter run
```

## Tangkapan Layar (`screenshots/`)
| Login Owner | Beranda Owner | Beranda Kasir (RBAC) |
|---|---|---|
| ![Login](screenshots/01_login_owner.png) | ![Beranda](screenshots/02_beranda_antrean.png) | ![Kasir](screenshots/07_beranda_kasir_rbac.png) |

| Buat Order Baru | Detail Nota & WA | Laporan & Tarif Owner |
|---|---|---|
| ![Order](screenshots/03_buat_order_baru.png) | ![Nota](screenshots/04b_detail_nota_whatsapp.png) | ![Laporan](screenshots/06_laporan_tarif_owner.png) |
