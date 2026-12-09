# 📘 User Manual — Peserta (Participant)

Panduan ini menjelaskan cara menggunakan **Eventify** sebagai peserta: mencari event, memesan tiket, membayar, dan menampilkan tiket digital.

> Panduan untuk admin: [USER_MANUAL_ADMIN.md](USER_MANUAL_ADMIN.md)

---

## Daftar Isi
1. [Masuk ke Aplikasi](#1-masuk-ke-aplikasi)
2. [Membuat Akun](#2-membuat-akun)
3. [Login](#3-login)
4. [Mengenal Navbar](#4-mengenal-navbar)
5. [Menjelajahi Event](#5-menjelajahi-event)
6. [Melihat Detail Event](#6-melihat-detail-event)
7. [Memesan Tiket](#7-memesan-tiket)
8. [Membayar Pesanan](#8-membayar-pesanan)
9. [Melihat & Menggunakan Tiket](#9-melihat--menggunakan-tiket)
10. [Logout](#10-logout)
11. [FAQ & Pemecahan Masalah](#11-faq--pemecahan-masalah)

---

## 1. Masuk ke Aplikasi

1. Buka `http://localhost:8080/PROJECT1/` di browser.
2. Pada halaman awal, klik tombol **Enter**.
3. Kamu akan diarahkan ke halaman **Login**.

---

## 2. Membuat Akun

Jika belum punya akun:

1. Di halaman Login, klik tautan **or Sign up**.
2. Isi formulir:

   | Kolom | Keterangan |
   |-------|------------|
   | Full Name | Nama lengkap (wajib) |
   | Email Address | Email aktif, belum pernah terdaftar (wajib) |
   | Phone Number | Nomor HP (opsional) |
   | Password | **Minimal 6 karakter dan mengandung minimal 1 huruf besar** |
   | Confirm Password | Ulangi password yang sama |

3. Klik **Create Account**. Setelah berhasil, login menggunakan email dan password tersebut.

> Akun yang dibuat lewat registrasi selalu berperan sebagai **Peserta**.

---

## 3. Login

1. Masukkan **Email** dan **Password**.
2. Klik **Log in**.
3. Peserta otomatis diarahkan ke halaman **Jelajahi Event**.

Jika muncul pesan kesalahan, periksa kembali email/password (huruf besar–kecil berpengaruh pada password).

---

## 4. Mengenal Navbar

Navbar selalu tampil di bagian atas setiap halaman:

| Bagian | Fungsi |
|--------|--------|
| Logo **Eventify** (kiri) | Kembali ke halaman Jelajahi Event |
| **Jelajahi Event** | Daftar semua event |
| **Tiket Saya** | Daftar tiket & pesanan kamu |
| Nama / avatar (kanan) | Membuka menu profil: nama & email akun, **Tiket Saya**, dan **Keluar** |

---

## 5. Menjelajahi Event

Halaman **Jelajahi Event** (`/events`) terdiri dari:

### a. Banner atas
- Sapaan dan **kotak pencarian**. Ketik nama event lalu tekan **Enter** atau klik **Cari**.
- Kartu **Event terdekat** di sebelah kanan — event berikutnya yang akan berlangsung. Klik untuk langsung melihat detail.

### b. Filter
- **Kategori**: Semua, Art, Education, Food, Music, Sport, Technology, dll.
- **Kota**: Semua, Bandung, Jakarta, Surabaya, Yogyakarta.

Filter dapat dikombinasikan, misalnya *Sport* + *Bandung*. Di bawah filter terlihat jumlah event yang ditemukan beserta tombol **Hapus filter** untuk mengembalikan tampilan semula.

### c. Daftar event
- **Akan Datang** — event yang masih bisa dipesan, diurutkan dari yang terdekat.
- **Sudah Berakhir** — event yang tanggalnya sudah lewat, ditandai label **Selesai** dan tampil lebih pudar. Event ini tidak bisa dipesan.

Setiap kartu menampilkan gambar, kategori, tanggal, jam, lokasi, dan **harga mulai**. Klik kartu atau tombol **Detail** untuk membuka detail event.

---

## 6. Melihat Detail Event

Halaman detail berisi:
- Banner event, kategori, dan judul
- Tanggal, jam, lokasi, dan kapasitas
- Deskripsi lengkap
- Daftar **jenis tiket** beserta harga dan sisa kuota
- Kartu pemesanan di sisi kanan

Tombol pada kartu pemesanan:

| Tombol | Arti |
|--------|------|
| **Pesan Tiket** | Lanjut ke halaman pemesanan |
| **Pemesanan Ditutup** (abu-abu) | Event sudah berakhir |
| **Tiket Habis** | Seluruh kuota sudah terjual |
| **Bagikan Event** | Menyalin/membagikan tautan event |

Klik **← Kembali ke daftar event** di kiri atas untuk kembali ke daftar event.

---

## 7. Memesan Tiket

Pemesanan dilakukan dalam **3 langkah** yang terlihat pada indikator di atas halaman:
**① Pilih Tiket → ② Pembayaran → ③ Selesai**

Di halaman **Pilih Tiket**:

1. **Pilih jenis tiket** (misalnya Regular atau VIP). Sisa kuota tampil pada setiap pilihan.
2. **Atur jumlah tiket** dengan tombol **–** / **+**. Maksimal 10 tiket per pesanan atau sebanyak sisa kuota.
3. **Pilih metode pembayaran**:
   - QRIS
   - E-Wallet (GoPay, OVO, DANA, ShopeePay, LinkAja)
   - Transfer Bank
   - Kartu Debit / Kredit (Visa, Mastercard, JCB, GPN)
4. Periksa **Ringkasan** di sebelah kanan (harga × jumlah = total).
5. Klik **Lanjut ke Pembayaran**.

> Tombol **Lanjut ke Pembayaran** baru aktif setelah jenis tiket dan metode pembayaran dipilih.

---

## 8. Membayar Pesanan

Halaman **Selesaikan Pembayaran** menyesuaikan metode yang dipilih.

### a. QRIS
1. Scan QR yang tampil dengan aplikasi e-wallet atau m-banking (QR juga bisa diunduh lewat **Simpan QR Pembayaran**).
2. Klik **Saya Sudah Bayar**.

### b. Transfer Bank
1. Salin **Nomor Virtual Account** dengan tombol **Salin Kode**.
2. Transfer sesuai nominal lewat ATM, Internet Banking, atau Mobile Banking.
3. Klik **Saya Sudah Bayar**.

### c. E-Wallet
1. **Pilih e-wallet**: GoPay, OVO, DANA, ShopeePay, atau LinkAja.
2. Isi **Nomor HP** yang terdaftar di e-wallet tersebut (otomatis terisi dari akun jika ada). Nomor harus diawali `08`, 10–13 digit.
3. Klik **Bayar dengan <nama e-wallet>**.
4. Layar *Menunggu konfirmasi* akan muncul — pada aplikasi sungguhan, di tahap ini kamu mengonfirmasi pembayaran dengan PIN di aplikasi e-wallet.

### d. Kartu Debit / Kredit
1. Isi data kartu:

   | Kolom | Keterangan |
   |-------|------------|
   | Nomor Kartu | 13–19 digit, otomatis diberi spasi. Jenis kartu (Visa, Mastercard, JCB, AMEX, GPN) terdeteksi otomatis dan tampil di gambar kartu |
   | Nama di Kartu | Sesuai yang tertera di kartu |
   | Masa Berlaku | Format `MM/YY`, tidak boleh sudah lewat |
   | CVV | 3 digit di belakang kartu (4 digit untuk AMEX) |

2. Klik **Bayar Rp …**. Jika ada data yang salah, pesan kesalahan muncul di bawah kolomnya.
3. Layar *Memverifikasi kartu* akan muncul, lalu pembayaran selesai.

> 🔒 Data kartu hanya dicek di browser dan **tidak dikirim maupun disimpan** di server.

Setelah pembayaran berhasil, halaman **Pembayaran Berhasil** muncul beserta **kode tiket** kamu.

Ingin membatalkan? Klik **Batalkan Pesanan** dan konfirmasi. Kuota tiket akan dikembalikan.

> ℹ️ Pada versi ini pembayaran bersifat **simulasi** — tidak ada uang yang benar-benar ditransfer.

Setelah berhasil, pilih **Lihat Tiket Saya** atau **Jelajahi Event Lain**.

---

## 9. Melihat & Menggunakan Tiket

Buka menu **Tiket Saya** di navbar.

Setiap tiket menampilkan nama event, jadwal, lokasi, jenis & jumlah tiket, total harga, dan status:

| Status | Arti | Tombol |
|--------|------|--------|
| 🟢 **Aktif** | Sudah dibayar, tiket siap dipakai | **Tampilkan QR** |
| 🟡 **Menunggu Pembayaran** | Pesanan belum dibayar | **Lanjutkan Pembayaran** → kembali ke halaman pembayaran |

### Menampilkan QR tiket
1. Klik **Tampilkan QR** pada tiket berstatus Aktif.
2. QR code dan kode tiket muncul di layar.
3. Klik **Simpan QR** untuk mengunduh gambar QR (file `Tiket-<kode>.png`).
4. **Tunjukkan QR ini kepada petugas di gate masuk event.**

Belum punya tiket? Halaman akan menampilkan tombol **Jelajahi Event**.

---

## 10. Logout

Klik nama/avatar di kanan atas navbar → **Keluar**.

---

## 11. FAQ & Pemecahan Masalah

**Saya tidak bisa memesan sebuah event.**  
Kemungkinan event sudah berakhir (label *Selesai* / tombol *Pemesanan Ditutup*) atau kuotanya habis (*Tiket Habis*).

**Jumlah tiket tidak bisa ditambah lagi.**  
Batas maksimal adalah 10 tiket per pesanan atau sisa kuota, mana yang lebih kecil.

**Filter kota tidak menampilkan apa pun.**  
Belum ada event di kota tersebut. Klik **Hapus filter** untuk melihat semua event.

**Saya menutup halaman pembayaran sebelum membayar.**  
Buka **Tiket Saya**, cari pesanan berstatus *Menunggu Pembayaran*, lalu klik **Lanjutkan Pembayaran**.

**Registrasi gagal karena password.**  
Password harus minimal 6 karakter dan mengandung minimal 1 huruf besar, serta sama dengan kolom konfirmasi.

**Saya diarahkan kembali ke halaman login.**  
Sesi login sudah berakhir. Silakan login kembali.
