# LaundryFlow: Smart Laundry Management System (Mobile)

Aplikasi mobile Flutter & Dart offline untuk pengelolaan operasional **Syaqil Laundry Ekspress** (Jl. Empat Lima, Balai Gadang, Kec. Koto Tangah, Kota Padang) menggunakan SQLite lokal (`syaqil_laundry.db`).

## Struktur Kode (Siap Presentasi & Live Coding)
- `lib/ubah_disini/` — Bagian UI, model, dan logika yang paling sering diubah saat live coding:
  - `model_data.dart` (`AppUser`, `LaundryService`, `LaundryOrder`, `OrderStatus`)
  - `logika_aplikasi.dart` (`LoginViewModel`, `OrdersViewModel`: filter, pencarian, counter, omzet)
  - `layar_login.dart`, `layar_beranda.dart`, `layar_buat_order.dart`, `layar_detail_nota.dart`, `layar_riwayat.dart`, `layar_laporan_tarif.dart`
- `lib/sistem/` — Infrastruktur inti (SQLite bridge, repository, tema, komponen bersama, WhatsApp helper):
  - `sqlite_service.dart`, `seed_memori.dart`, `whatsapp_helper.dart`, `tema_aplikasi.dart`, `komponen_umum.dart`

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
