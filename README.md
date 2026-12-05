# Sedekah Sehat Indonesia Peduli

Cara mendapatkan APK:
1. Buat repository baru di GitHub, unggah semua isi folder ini (termasuk folder `.github`).
2. Buka tab **Actions**, pilih **Build APK**, tunggu hingga hijau (sekitar 5-10 menit).
3. Buka run tersebut, unduh **SedekahSehat-apk** dari bagian Artifacts, ekstrak zip, hasilnya `app-release.apk`.

Mengubah data:
- Jadwal kegiatan: `assets/data/kegiatan.json`
- Materi edukasi: `assets/data/edukasi.json`
- Nomor admin dan warna: bagian atas `lib/main.dart`

Setiap perubahan yang di-commit akan membangun APK baru. Data saat ini masih CONTOH.
