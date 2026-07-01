# Katalog Mouse Gaming (Mouse Catalog Mobile App)

Aplikasi mobile berbasis Flutter yang berfungsi sebagai katalog dan toko online (e-commerce) khusus untuk produk mouse gaming. Aplikasi ini terintegrasi dengan backend API berbasis PHP dan database MySQL, serta menggunakan layanan API RajaOngkir untuk perhitungan biaya pengiriman (ongkos kirim) di Indonesia.

---

## 🚀 Fitur Utama

### 🔑 Autentikasi & Manajemen Pengguna
*   **Registrasi & Login**: Akun konsumen baru dengan validasi input.
*   **Profil Pengguna**: Lihat dan perbarui detail profil (nama, alamat, nomor telepon, kota, provinsi, kode pos).
*   **Ganti Password**: Ubah password akun secara aman langsung dari aplikasi.

### 📦 Katalog Produk
*   **Daftar Produk**: Menampilkan daftar mouse gaming dengan filter kategori/merek, pencarian, dan visualisasi gambar.
*   **Detail Produk**: Informasi lengkap mengenai nama produk, harga, stok, brand, deskripsi, dan statistik views.

### 🛒 Keranjang Belanja & Checkout
*   **Keranjang Belanja**: Tambah produk, ubah jumlah pesanan, dan hapus item belanjaan.
*   **Integrasi RajaOngkir**: Memilih provinsi dan kota tujuan pengiriman secara dinamis langsung dari database RajaOngkir.
*   **Hitung Ongkir**: Menghitung biaya pengiriman secara otomatis berdasarkan kurir pilihan (JNE, POS, TIKI).
*   **Checkout**: Membuat pesanan baru dengan detail pengiriman dan metode pembayaran transfer.

### 🧾 Transaksi & Riwayat
*   **Riwayat Pesanan**: Melihat status pesanan saat ini (Belum Dibayar, Diproses, Dikirim, Selesai).
*   **Unggah Bukti Pembayaran**: Upload bukti transfer (menggunakan kamera/galeri) untuk verifikasi admin.

---

## 🛠️ Tech Stack

*   **Frontend**: Flutter (Dart)
*   **Backend API**: PHP Native
*   **Database**: MySQL
*   **API Pihak Ketiga**: RajaOngkir API (Starter tier)

---

## 📂 Struktur Direktori Utama

```text
katalog_mousegaming/
├── android/                 # Konfigurasi platform Android
├── ios/                     # Konfigurasi platform iOS
├── lib/                     # Source code utama Flutter
│   ├── models/              # Model data Dart (CartItem, Order)
│   ├── screens/             # UI/Halaman Aplikasi (Login, Home, Cart, Checkout, dll)
│   ├── services/            # Logika koneksi API dan Keranjang Belanja
│   └── main.dart            # Entry point aplikasi Flutter
├── api_atlanta/             # Backend API berbasis PHP (Server)
│   ├── uploads/             # Folder penyimpanan bukti pembayaran
│   ├── .env                 # Konfigurasi database & RajaOngkir API di server
│   ├── config.php           # Koneksi database MySQL
│   ├── schema.sql           # Skema database MySQL
│   └── *.php                # Endpoint API (login, checkout, rajaongkir, dll)
├── .env                     # Konfigurasi alamat server API untuk Flutter
└── pubspec.yaml             # File dependensi project Flutter
```

---

## ⚙️ Petunjuk Setup & Instalasi (Windows & macOS)

### 1. Persiapan Database (MySQL via XAMPP)
#### 🔹 Di Windows:
1. Unduh dan instal **[XAMPP untuk Windows](https://www.apachefriends.org/)**.
2. Buka **XAMPP Control Panel** lalu klik tombol **Start** pada modul **Apache** dan **MySQL**.
3. Buka browser dan kunjungi **http://localhost/phpmyadmin**.
4. Buat database baru bernama `katalog_mouse`.
5. Pilih tab **Import**, unggah file [schema.sql](api_atlanta/schema.sql), lalu klik tombol **Import** (atau **Go**).

#### 🔹 Di macOS:
1. Aktifkan server Apache dan MySQL lokal Anda (melalui XAMPP macOS, MAMP, atau homebrew).
2. Buat database `katalog_mouse` dan import file [schema.sql](api_atlanta/schema.sql).

---

### 2. Setup Backend API (PHP)
#### 🔹 Di Windows:
Ada dua opsi untuk menjalankan backend API PHP di Windows:
*   **Cara A (Menggunakan folder htdocs XAMPP)**:
    1. Salin folder `api_atlanta` ke dalam folder `C:\xampp\htdocs\`.
    2. Buka file `C:\xampp\htdocs\api_atlanta\.env` dan sesuaikan konfigurasi database Anda.
    3. URL API Anda akan aktif di alamat: `http://localhost/api_atlanta/`.
*   **Cara B (Menjalankan CLI Server PHP - Direkomendasikan)**:
    1. Buka Command Prompt (CMD) / PowerShell di dalam folder `api_atlanta`.
    2. Jalankan server lokal dengan perintah:
       ```cmd
       php -S 0.0.0.0:8080
       ```
    3. URL API Anda akan aktif di alamat: `http://localhost:8080/`.

#### 🔹 Di macOS:
1. Pastikan file `.env` di folder `api_atlanta` sudah dikonfigurasi dengan benar.
2. Anda bisa menjalankan built-in server PHP di folder `api_atlanta` melalui terminal:
   ```bash
   php -S 0.0.0.0:8080
   ```

> [!NOTE]
> Jangan lupa mengisi `RAJAONGKIR_API_KEY` dan `RAJAONGKIR_BASE_URL` di file [api_atlanta/.env](api_atlanta/.env) Anda.

---

### 3. Setup SDK Flutter di Windows
1. Unduh file zip SDK Flutter dari [Situs Resmi Flutter Windows](https://docs.flutter.dev/get-started/install/windows).
2. Ekstrak file zip ke direktori aman (misalnya `C:\src\flutter`).
3. Daftarkan path binary Flutter ke dalam **Environment Variables** sistem Windows:
   * Cari **"Edit the system environment variables"** pada menu Start Windows.
   * Klik tombol **Environment Variables...**.
   * Pada kolom **User variables**, pilih variabel bernama **Path**, lalu klik **Edit...**.
   * Klik **New**, lalu masukkan: `C:\src\flutter\bin`.
   * Klik **OK** pada semua jendela untuk menyimpan pengaturan.
4. Buka terminal baru (CMD/PowerShell) dan jalankan pemeriksaan:
   ```cmd
   flutter doctor
   ```
5. Setujui semua lisensi SDK Android dengan menjalankan:
   ```cmd
   flutter doctor --android-licenses
   ```

---

### 4. Konfigurasi Koneksi Flutter ke API
1. Buka file [.env](.env) pada root folder project Flutter.
2. Ketahui IP Address lokal PC Anda. Di Windows, ketik perintah berikut di CMD:
   ```cmd
   ipconfig
   ```
   Cari baris **IPv4 Address** (contoh: `192.168.1.15`).
3. Masukkan IP lokal tersebut ke konfigurasi `.env` Flutter:
   ```env
   BASE_URL=http://<IP_KOMPUTER_ANDA>:8080/api_atlanta
   ```
   *(Gunakan alamat IP lokal komputer agar HP fisik Android Anda dapat menghubungi server lokal komputer).*
4. Unduh paket dependensi Flutter:
   ```bash
   flutter pub get
   ```

---

## 📱 Cara Menjalankan & Menghubungkan HP Android ke PC Windows

Jika Anda ingin mendeploy dan menjalankan aplikasi langsung di HP fisik Anda menggunakan koneksi **Wireless Debugging (Tanpa Kabel)** di Windows:

### 1. Konfigurasi Jalur ADB di Windows
Agar perintah `adb` dapat dikenali secara global di Windows, daftarkan lokasi SDK tools Android Anda ke **Environment Variables** (langkahnya sama seperti mendaftarkan Flutter). Path defaultnya biasanya adalah:
```text
C:\Users\<Nama_User_Windows_Anda>\AppData\Local\Android\Sdk\platform-tools
```

### 2. Hubungkan HP via Wireless Debugging
1. Pastikan HP Android dan PC Windows Anda terhubung ke **Wi-Fi yang sama**.
2. Aktifkan **Opsi Developer** dan opsi **Wireless Debugging** pada HP Android Anda.
3. Klik menu **Wireless Debugging** lalu ketuk opsi **Pair device with pairing code**. Anda akan melihat informasi IP address, Port pairing, serta Pairing Code.
4. Buka CMD di Windows, lalu jalankan perintah pairing:
   ```cmd
   adb pair <IP_ADDRESS>:<PORT_PAIRING>
   ```
   Masukkan kode pairing yang muncul di layar HP Anda.
5. Setelah berhasil ter-pairing, catat alamat IP dan Port utama koneksi yang berada di bawah judul **"IP address & Port"** di menu utama Wireless Debugging HP Anda.
6. Lakukan koneksi utama dengan perintah:
   ```cmd
   adb connect <IP_ADDRESS>:<PORT_KONEKSI>
   ```
7. Pastikan perangkat Android terdeteksi dengan menjalankan:
   ```cmd
   flutter devices
   ```

### 3. Jalankan Aplikasi
Jalankan aplikasi katalog ke HP Anda melalui perintah:
```cmd
flutter run
```

---

## 🌐 Catatan Penting: Jaringan Kampus / Timeout RajaOngkir
> [!IMPORTANT]
> Jika Anda berada di jaringan internet yang memblokir akses ke server RajaOngkir (seperti Wi-Fi kampus/kantor), backend PHP project ini telah dilengkapi dengan sistem **Offline Mock Fallback**. 
> Backend akan mendeteksi gangguan jaringan secara otomatis dan menyajikan data wilayah serta kalkulasi ongkir simulasi (offline) agar proses checkout dan transaksi belanja di aplikasi Flutter Anda tetap dapat diuji hingga selesai dengan sukses!
