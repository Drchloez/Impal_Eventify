<div align="center">
  <img src="web/images/logo.png" alt="Eventify Logo" width="250">

# Eventify mantap josjis

### Event Management & Ticketing System

Platform berbasis web untuk mengelola event, pemesanan tiket, pembayaran, dan pembuatan tiket digital secara terintegrasi.

*Proyek Tugas Besar Implementasi Perangkat Lunak*  
*Fakultas Informatika, Universitas Telkom (2026)*

</div>

---

## 📖 Latar Belakang

Eventify merupakan aplikasi manajemen event dan pemesanan tiket berbasis web yang dikembangkan untuk membantu proses pengelolaan event secara digital. Sistem ini memungkinkan penyelenggara untuk mengelola event, tiket, dan peserta dengan lebih efisien dibandingkan metode manual.

Aplikasi dibangun menggunakan konsep **Object-Oriented Programming (OOP)** dengan teknologi **Java Servlet**, **JSP**, dan **MySQL/MariaDB** sebagai database utama.

---

## 📘 Panduan Pengguna

| Role | Dokumen |
|------|---------|
| 👤 Peserta (Participant) | [docs/USER_MANUAL_PESERTA.md](docs/USER_MANUAL_PESERTA.md) |
| 🛡️ Admin | [docs/USER_MANUAL_ADMIN.md](docs/USER_MANUAL_ADMIN.md) |

---

## ✨ Fitur Utama

### 👤 Autentikasi
- Login & registrasi akun peserta (validasi password minimal 6 karakter + 1 huruf besar)
- Logout melalui menu profil di navbar
- Role-based access: **Admin** dan **Participant** diarahkan ke halaman yang berbeda setelah login

### 📅 Jelajahi Event (Peserta)
- Kartu **Event terdekat** di bagian atas halaman
- Pencarian event berdasarkan nama
- Filter **kategori** (Music, Technology, Food, Sport, Art, Education, Other)
- Filter **kota**: Bandung, Jakarta, Surabaya, Yogyakarta
- Pemisahan **Akan Datang** dan **Sudah Berakhir** (event lewat ditandai & tidak bisa dipesan)
- Halaman detail event: deskripsi, jadwal, lokasi, kapasitas, jenis tiket, dan tombol bagikan

### 🛒 Pemesanan Tiket
- Alur 3 langkah dengan indikator progres: **Pilih Tiket → Pembayaran → Selesai**
- Pilih jenis tiket, jumlah (maks. 10 / sisa kuota), dan metode pembayaran dalam satu halaman
- Ringkasan harga otomatis
- Validasi ketersediaan kuota

### 💳 Pembayaran (simulasi)
- **QRIS**: QR pembayaran yang bisa diunduh + kode referensi
- **Transfer Bank**: nomor Virtual Account yang bisa disalin
- **E-Wallet**: pilih GoPay, OVO, DANA, ShopeePay, atau LinkAja + nomor HP terdaftar
- **Kartu Debit / Kredit**: form nomor kartu, nama, masa berlaku, CVV dengan deteksi jenis kartu (Visa, Mastercard, JCB, AMEX, GPN), validasi Luhn & kedaluwarsa, serta pratinjau kartu. Data kartu tidak dikirim ke server
- Batalkan pesanan kapan saja sebelum dibayar (kuota dikembalikan)

### 🎟 Tiket Digital
- Kode tiket unik setelah pembayaran
- Halaman **Tiket Saya**: status *Aktif* / *Menunggu Pembayaran*
- QR code tiket yang dapat ditampilkan dan disimpan sebagai gambar

### 🛡️ Panel Admin
- Ringkasan: total event, akan datang, sudah berakhir, kapasitas event mendatang
- Tabel data event dengan pencarian dan filter kategori / kota / status
- Status otomatis: *Akan datang*, *X hari lagi*, *Hari ini*, *Selesai*
- Tambah, edit, hapus event (dengan konfirmasi)
- Kelola jenis tiket, harga, dan kuota (tiket yang sudah terjual dilindungi)
- Pratinjau kartu event secara langsung saat mengisi form

---

## 💻 Teknologi yang Digunakan

| Teknologi | Kegunaan |
|------------|-----------|
| Java (Servlet & JSP) | Backend & tampilan web |
| MySQL / MariaDB | Database |
| JDBC (MySQL Connector/J 9.7.0) | Koneksi database |
| Apache Tomcat | Web server |
| Bootstrap 5.3 + Bootstrap Icons | Komponen UI |
| HTML / CSS / JavaScript | User interface |
| NetBeans (Ant) | IDE & build |

---

## 🚀 Cara Menjalankan

### Prasyarat
- JDK 8 atau lebih baru
- Apache Tomcat 9 (mis. bawaan XAMPP)
- MySQL / MariaDB (mis. bawaan XAMPP)
- NetBeans IDE (disarankan)

### Langkah
1. **Siapkan database.** Jalankan MySQL lalu import file SQL:
   ```bash
   mysql -u root < eventify_database.sql
   mysql -u root eventify_database < eventify_upcoming_events.sql   # opsional: contoh event Bandung Des 2026 – Jun 2027
   ```
   Atau import lewat phpMyAdmin.
2. **Atur koneksi** di `src/java/database/DBConnection.java` jika user/password MySQL berbeda:
   ```java
   URL      = "jdbc:mysql://localhost:3306/eventify_database"
   USER     = "root"
   PASSWORD = ""
   ```
3. **Build & deploy.** Buka project di NetBeans → *Clean and Build* → *Run*. Pastikan `mysql-connector-j-9.7.0.jar` sudah ada di Libraries.
4. **Buka aplikasi** di `http://localhost:8080/PROJECT1/`.

### Akun Demo

| Role | Email | Password |
|------|-------|----------|
| Admin | `admin@eventify.com` | `admin123` |
| Peserta | `budi@mail.com` | `user123` |

> Akun demo hanya untuk pengujian lokal. Ganti password sebelum digunakan di luar lingkungan pengembangan.

---

## 🧩 Implementasi Object-Oriented Programming

### 🔒 Encapsulation
Data penting seperti informasi pengguna, event, booking, dan pembayaran disimpan menggunakan atribut private serta diakses melalui getter dan setter.

### 🧬 Inheritance
Class `Admin` dan `Participant` mewarisi atribut serta method dari abstract class `User`.

### 🎭 Polymorphism
Metode pembayaran memiliki implementasi berbeda melalui:
- `QRISPayment`
- `EWalletPayment`
- `BankTransferPayment`
- `CreditCardPayment`

### 🏗 Abstraction
Abstract class `User` digunakan sebagai dasar seluruh jenis pengguna dalam sistem.

### 🔌 Interface
Interface `PaymentMethod` digunakan untuk mendukung berbagai metode pembayaran yang fleksibel.

---

## 🗄 Struktur Database

Database **`eventify_database`** terdiri dari tabel:

| Tabel | Isi |
|-------|-----|
| `users` | Akun admin & peserta |
| `events` | Data event (judul, kategori, tanggal, jam, lokasi, kapasitas, gambar) |
| `ticket_types` | Jenis tiket per event (nama, harga, kuota) |
| `bookings` | Pemesanan tiket & status pembayaran (`pending` / `paid` / `cancelled`) |
| `tickets` | Tiket digital dengan kode unik |

---

## 🔗 Halaman & URL

| URL | Halaman | Akses |
|-----|---------|-------|
| `/` | Landing page | Publik |
| `/login.jsp`, `/register.jsp` | Login & registrasi | Publik |
| `/events` | Jelajahi event | Peserta |
| `/event-detail?id=` | Detail event | Peserta |
| `/booking?eventId=` | Pilih tiket & metode bayar | Peserta |
| `/payment?bookingId=` | Selesaikan pembayaran | Peserta |
| `/booking-success` | Pembayaran berhasil | Peserta |
| `/my-tickets` | Tiket saya | Peserta |
| `/admin/events` | Kelola event | Admin |
| `/admin/events?action=new` / `?action=edit&id=` | Tambah / edit event | Admin |

---

## 📂 Struktur Project

```text
IMPAL FIX/
├── src/java/
│   ├── controller/      # Servlet: Login, Register, EventList, EventDetail,
│   │                    #          Booking, Payment, Success, MyTicket, AdminEvent
│   ├── database/        # DBConnection
│   ├── model/           # User, Admin, Participant, Event, TicketType,
│   │                    # Booking, Ticket, PaymentMethod + implementasinya
│   └── util/            # InputValidator
│
├── web/
│   ├── WEB-INF/
│   │   ├── jspf/        # helpers.jspf (format tanggal/rupiah, filter kota)
│   │   │                # navbar.jspf (navbar bersama semua halaman)
│   │   └── web.xml
│   ├── css/             # theme.css (design system), dashboard, admin, booking, dll.
│   ├── images/
│   ├── index.jsp        # landing page
│   ├── login.jsp, register.jsp
│   ├── dashboard.jsp, event-detail.jsp, booking.jsp,
│   ├── payment.jsp, success.jsp, myticket.jsp
│   └── admin-dashboard.jsp, admin-event-form.jsp
│
├── docs/                # User manual per role
├── eventify_database.sql
├── eventify_upcoming_events.sql
└── README.md
```

---

<div align="center">

## 👥 Tim Pengembang

| Nama | NIM |
|--------|--------|
| Ghaisan Hanifah Siregar | 103012400322 |
| Zaskia Amelia Nurudin | 103012400290 |
| Dhimas Rafi Noer Wicaksono | 103012400103 |

**© 2026 Eventify Team — Implementasi Perangkat Lunak**

</div>
