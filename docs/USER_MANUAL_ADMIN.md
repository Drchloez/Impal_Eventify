# 🛡️ User Manual — Admin

Panduan ini menjelaskan cara mengelola event di **Eventify** sebagai admin: melihat data event, menambah, mengubah, dan menghapus event beserta jenis tiketnya.

> Panduan untuk peserta: [USER_MANUAL_PESERTA.md](USER_MANUAL_PESERTA.md)

---

## Daftar Isi
1. [Login sebagai Admin](#1-login-sebagai-admin)
2. [Mengenal Navbar Admin](#2-mengenal-navbar-admin)
3. [Halaman Kelola Event](#3-halaman-kelola-event)
4. [Mencari & Memfilter Event](#4-mencari--memfilter-event)
5. [Membaca Tabel Event](#5-membaca-tabel-event)
6. [Menambah Event Baru](#6-menambah-event-baru)
7. [Mengedit Event](#7-mengedit-event)
8. [Mengelola Jenis Tiket](#8-mengelola-jenis-tiket)
9. [Menghapus Event](#9-menghapus-event)
10. [Melihat Event dari Sisi Peserta](#10-melihat-event-dari-sisi-peserta)
11. [Logout](#11-logout)
12. [FAQ & Pemecahan Masalah](#12-faq--pemecahan-masalah)

---

## 1. Login sebagai Admin

1. Buka `http://localhost:8080/PROJECT1/` lalu klik **Enter**.
2. Masukkan email dan password akun admin, lalu klik **Log in**.
3. Admin otomatis diarahkan ke halaman **Kelola Event** (`/admin/events`).

> Akun admin tidak dapat dibuat lewat halaman registrasi. Registrasi selalu menghasilkan akun peserta; akun admin dibuat langsung di database (kolom `role = 'admin'` pada tabel `users`).
>
> Akun demo lokal: `admin@eventify.com` / `admin123`.

---

## 2. Mengenal Navbar Admin

| Bagian | Fungsi |
|--------|--------|
| Logo **Eventify** (kiri) | Kembali ke Kelola Event |
| **Kelola Event** | Halaman utama admin |
| Nama / avatar (kanan) | Membuka menu profil: nama, email akun, label **Administrator**, dan **Keluar** |

Menu peserta (*Jelajahi Event*, *Tiket Saya*) tidak tampil untuk admin.

---

## 3. Halaman Kelola Event

Halaman utama admin berbentuk **tampilan data** agar mudah dipantau:

```
┌──────────────────────────────────────────────────────────┐
│ Kelola Event                          [+ Tambah Event]   │
├──────────┬──────────┬──────────────┬─────────────────────┤
│ Total    │ Akan     │ Sudah        │ Kapasitas event     │
│ event    │ datang   │ berakhir     │ mendatang           │
├──────────┴──────────┴──────────────┴─────────────────────┤
│ [Cari...] [Kategori ▾] [Kota ▾] [Status ▾] [Terapkan]    │
├──────────────────────────────────────────────────────────┤
│ ID │ Event │ Kategori │ Jadwal │ Lokasi │ ... │ Aksi     │
│ ...                                                      │
├──────────────────────────────────────────────────────────┤
│ Menampilkan X dari Y event                               │
└──────────────────────────────────────────────────────────┘
```

### Kotak ringkasan
| Kotak | Isi | Bisa diklik? |
|-------|-----|--------------|
| **Total event** | Jumlah seluruh event | ✅ Menampilkan semua event |
| **Akan datang** | Event yang belum berlangsung | ✅ Filter hanya event akan datang |
| **Sudah berakhir** | Event yang tanggalnya sudah lewat | ✅ Filter hanya event selesai |
| **Kapasitas event mendatang** | Total kapasitas seluruh event akan datang | — |

Kotak yang sedang aktif ditandai garis pink.

### Notifikasi
Setelah menyimpan atau menghapus, muncul pesan di atas halaman:
- 🟢 *Event berhasil dibuat!*
- 🟢 *Event berhasil diperbarui!*
- 🟡 *Event berhasil dihapus.*

---

## 4. Mencari & Memfilter Event

Gunakan toolbar di atas tabel:

| Kontrol | Fungsi |
|---------|--------|
| **Cari judul atau lokasi** | Ketik kata kunci lalu tekan Enter / **Terapkan** |
| **Kategori** | Music, Technology, Food, Sport, Art, Education, Other |
| **Kota** | Bandung, Jakarta, Surabaya, Yogyakarta |
| **Status** | Akan datang / Sudah berakhir |
| **Reset** | Menghapus semua filter (muncul jika ada filter aktif) |

Dropdown langsung menerapkan filter saat dipilih. Semua filter dapat digabung, misalnya *Sport* + *Bandung* + *Akan datang*.

> Filter kota mencocokkan teks pada kolom **Lokasi**. Agar event masuk filter kota, tuliskan nama kota di lokasi, mis. `Stadion GBLA, Bandung`. Untuk Yogyakarta, kata *Jogja*, *Yogya*, *Sleman*, dan *Bantul* juga dikenali.

---

## 5. Membaca Tabel Event

| Kolom | Keterangan |
|-------|------------|
| **ID** | Nomor unik event |
| **Event** | Judul event — klik untuk langsung membuka form edit |
| **Kategori** | Kategori event |
| **Jadwal** | Tanggal dan jam mulai (WIB) |
| **Lokasi** | Tempat & kota |
| **Kapasitas** | Kapasitas total event |
| **Harga mulai** | Harga tiket termurah (– jika belum ada jenis tiket) |
| **Status** | Lihat tabel di bawah |
| **Aksi** | ✏️ Edit · 👁 Lihat · 🗑 Hapus |

### Status event
| Label | Arti |
|-------|------|
| 🟢 **Akan datang** | Event lebih dari 14 hari lagi |
| 🟡 **X hari lagi** | Event dalam 14 hari ke depan — perlu perhatian |
| 🟡 **Hari ini** | Event berlangsung hari ini |
| ⚪ **Selesai** | Tanggal event sudah lewat (baris tampil abu-abu) |

Urutan tabel: event akan datang (terdekat di atas), kemudian event yang sudah selesai (terbaru di atas).

---

## 6. Menambah Event Baru

1. Klik **+ Tambah Event** di kanan atas.
2. Isi formulir di sisi kiri:

   **Informasi Event**
   | Kolom | Keterangan |
   |-------|------------|
   | Judul Event * | Nama event |
   | Deskripsi | Penjelasan event untuk peserta |
   | Kategori | Pilih salah satu kategori |
   | Kapasitas * | Jumlah maksimal peserta |

   **Waktu & Tempat**
   | Kolom | Keterangan |
   |-------|------------|
   | Tanggal * | Tanggal event |
   | Jam Mulai * | Jam mulai (WIB) |
   | Lokasi * | Nama tempat dan **kota** (contoh: `Sabuga, Bandung`) |

   **Gambar Banner**
   | Kolom | Keterangan |
   |-------|------------|
   | URL Gambar | Link gambar (`https://...`). Kosongkan untuk gambar default |

   **Jenis Tiket** — lihat [bagian 8](#8-mengelola-jenis-tiket). Minimal satu jenis tiket wajib diisi.

3. Perhatikan **Pratinjau di halaman peserta** di sisi kanan. Kartu ini berubah langsung saat kamu mengetik judul, tanggal, lokasi, kategori, gambar, dan harga — sehingga kamu bisa melihat tampilan event sebelum disimpan.
4. Klik **Buat Event**. Klik **Batal** untuk kembali tanpa menyimpan.

Kolom bertanda **\*** wajib diisi.

---

## 7. Mengedit Event

1. Di tabel, klik **judul event** atau tombol ✏️ **Edit**.
2. Ubah data yang diperlukan (form sama seperti tambah event, sudah terisi data lama).
3. Klik **Simpan Perubahan**.

Tombol tambahan di sisi kanan:
- **Batal** — kembali ke Kelola Event tanpa menyimpan.
- **Buka halaman event** — membuka halaman detail event versi peserta di tab baru.

---

## 8. Mengelola Jenis Tiket

Setiap baris jenis tiket berisi **Nama**, **Harga (Rp)**, dan **Kuota**.

| Label baris | Arti |
|-------------|------|
| **Tersimpan** (ungu) | Jenis tiket yang sudah ada di database |
| **Baru** (hijau) | Jenis tiket baru yang akan ditambahkan saat disimpan |

- **Menambah jenis tiket:** klik **+ Tambah Jenis Tiket**, lalu isi baris baru.
- **Menghapus baris:** klik tombol ✕ di ujung baris.
- **Harga 0** akan ditampilkan sebagai *Gratis* di pratinjau.

### Aturan tiket yang sudah terjual
Pada mode edit, setiap jenis tiket menampilkan keterangan *Terjual N tiket*.
- Jenis tiket yang **sudah terjual tidak bisa dihapus** (tombol ✕ tidak tampil).
- **Kuota tidak boleh lebih kecil** dari jumlah tiket yang sudah terjual.

---

## 9. Menghapus Event

1. Klik tombol 🗑 **Hapus** pada baris event.
2. Akan muncul konfirmasi: *Hapus event "…"? Semua tiket & pesanan terkait ikut terhapus.*
3. Klik **OK** untuk menghapus, atau **Cancel** untuk membatalkan.

> ⚠️ **Penghapusan bersifat permanen.** Seluruh jenis tiket, pesanan, dan tiket peserta untuk event tersebut ikut terhapus dan tidak bisa dikembalikan. Untuk event yang sudah memiliki pembeli, pertimbangkan mengedit informasinya daripada menghapus.

---

## 10. Melihat Event dari Sisi Peserta

Klik tombol 👁 **Lihat** pada tabel (atau **Buka halaman event** di form edit). Halaman detail event akan terbuka di tab baru persis seperti yang dilihat peserta — berguna untuk mengecek deskripsi, gambar, dan jenis tiket setelah disimpan.

---

## 11. Logout

Klik nama/avatar di kanan atas navbar → **Keluar**.

---

## 12. FAQ & Pemecahan Masalah

**Event saya tidak muncul saat difilter kota.**  
Pastikan nama kota tertulis di kolom **Lokasi** (mis. `..., Bandung`).

**Gambar event tidak tampil.**  
Periksa URL gambar dapat dibuka langsung di browser dan diawali `https://`. Jika gagal dimuat, sistem otomatis memakai gambar default.

**Tidak bisa menurunkan kuota tiket.**  
Kuota tidak boleh di bawah jumlah tiket yang sudah terjual.

**Tombol hapus jenis tiket tidak ada.**  
Jenis tiket tersebut sudah memiliki penjualan sehingga dilindungi.

**Event sudah lewat tetapi masih ada di daftar.**  
Event yang sudah lewat tidak dihapus otomatis; statusnya berubah menjadi *Selesai* dan peserta tidak bisa memesannya lagi. Gunakan filter **Status → Akan datang** untuk menyembunyikannya.

**Saya diarahkan ke halaman login.**  
Sesi sudah berakhir atau akun yang dipakai bukan admin. Login kembali dengan akun admin.
