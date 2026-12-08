# Pet Care Simulator

Aplikasi virtual pet berbasis Flutter. Dikerjakan oleh tiga anggota dengan pembagian modul.

## Anggota Kelompok

| Nama | NIM | Modul | Pemilik |
|---|---|---|---|
| Christian Farrel Tanmel | 2086022510011 | Pets & Time | `features/pets/`, `features/time/` |
| Evelyn Tjandinegara | 2086022510001 | Shop & Wallet | `features/shop/`, `features/wallet/` |
| Dayrren Adriel Sujaya | 2086022510018 | Expeditions & Achievements | `features/expeditions/`, `features/achievements/` |

## Kode Twist

Kelompok ini mengerjakan twist berikut:

| Kode | Twist | Pemilik | Keterangan |
|---|---|---|---|
| TW-07 | Obat maksimal 2 per hari | Shop & Wallet | `DailyPurchaseRepository`, lihat ADR-4 |
| TW-08 | Market day: diskon 20% di Day 3 | Shop & Wallet | `PricingRules.priceAt`, berlaku untuk semua item |

## Cara Menjalankan App

Prasyarat: Flutter SDK (channel stable) dan emulator Android atau perangkat fisik.

```
flutter pub get
flutter run
```

## Cara Menjalankan Test

```
flutter test
```

Untuk modul tertentu:

```
flutter test test/features/shop/
flutter test test/features/wallet/
```

## Struktur Folder

Setiap fitur memiliki tiga lapisan: 
- `data/` (implementasi repository dan data source), 
- `domain/` (kontrak, model, use case, dan aturan), dan 
- `presentation/` (ViewModel dan View). 

Lihat `docs/ADR.md` untuk alasan pemilihan struktur.

## Dokumentasi Keputusan

Keputusan desain dicatat di `docs/ADR.md`.