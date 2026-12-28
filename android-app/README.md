# Loji Express Android

APK Android berbasis WebView untuk situs Loji Express yang sudah ada.

## Fitur
- Membuka katalog pelanggan dari situs resmi.
- Menu Dashboard Admin membuka halaman admin yang sudah memakai autentikasi Supabase.
- Mendukung upload foto produk melalui pemilih berkas Android.
- Mendukung izin lokasi untuk perhitungan ongkir.
- Tautan WhatsApp dan tautan eksternal dibuka melalui aplikasi Android yang sesuai.

## Build
Workflow GitHub Actions `.github/workflows/android-apk.yml` membangun APK debug ketika file Android berubah atau saat dijalankan manual.

Hasil: `app/build/outputs/apk/debug/app-debug.apk`.

APK debug cocok untuk uji internal. Distribusi publik sebaiknya memakai APK release yang ditandatangani dengan keystore privat dan GitHub Actions Secrets.
