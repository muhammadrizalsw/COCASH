# COCASH

Aplikasi pengelolaan keuangan kas kelas mahasiswa berbasis mobile (**Flutter**) dan backend REST API (**Laravel + MySQL**) untuk menciptakan transparansi pencatatan iuran, pemasukan, pengeluaran, serta verifikasi pembayaran secara *real-time*.

---
# FIGMA
https://www.figma.com/design/XSR3iLN5XSwzzaCfTT8VN1/COCASH-UI-UX-Design?node-id=42-2&t=qTsVvObUaGdyN2Tz-1

# LAPORAN
https://docs.google.com/document/d/1I8MMuJ0LA2nzruZk97W77L8toHsJq1FllJLVjy0VoBc/edit?usp=sharing

## Struktur Proyek
- `frontend/` - Aplikasi mobile (Flutter)
- `backend/` - Server & REST API (Laravel)

---

## Fitur Utama

### Bendahara
- **Dashboard Kas:** Memantau total saldo kas, total pemasukan, total pengeluaran, dan status tagihan mahasiswa.
- **Verifikasi Pembayaran:** Menyetujui atau menolak bukti pembayaran iuran anggota (QRIS / Transfer).
- **Pencatatan Kas Masuk & Keluar:** Mencatat transaksi pemasukan non-iuran dan pengeluaran operasional kelas.
- **Laporan Keuangan:** Menghasilkan rekapitulasi laporan kas berdasarkan periode.

### Anggota Kelas
- **Transparansi Saldo:** Melihat saldo kas kelas terkini dan riwayat pengeluaran kelas secara terbuka.
- **Pembayaran Iuran:** Melihat tagihan iuran per periode dan mengunggah bukti pembayaran.
- **Notifikasi:** Menerima pemberitahuan status verifikasi pembayaran.

---

## Metode Pengembangan Perangkat Lunak

Dalam pengembangan aplikasi **COCASH**, digunakan pendekatan metode pengembangan RPL yang terstruktur namun adaptif terhadap kebutuhan antarmuka mobile dan kecepatan integrasi modul, yaitu **Metode Prototyping** dan **Metode RAD (*Rapid Application Development*)**:

### 1. Metode Prototyping (Fokus pada Aplikasi Mobile & UI/UX)
Metode ini memiliki urutan tahapan yang jelas seperti *Waterfall* sehingga mudah disusun menjadi bab-bab laporan, namun mengakomodasi proses pembuatan rancangan antarmuka awal dan uji coba tampilan sebelum sistem penuh dihubungkan ke database.

- **Tahap 1: Komunikasi & Analisis Kebutuhan (*Communication & Requirements*)**
  Mengidentifikasi kebutuhan aktor (**Bendahara** dan **Anggota Kelas**) serta mendefinisikan fitur inti seperti pencatatan iuran, verifikasi bukti bayar QRIS/transfer, dan transparansi saldo kas.
- **Tahap 2: Perancangan Cepat (*Quick Design*)**
  Merancang alur kerja (*Use Case Diagram*, *Activity Diagram*), struktur database MySQL (*ERD* untuk 7 tabel), serta tata letak antarmuka (*wireframe*) aplikasi mobile CoCash.
- **Tahap 3: Pembentukan Prototipe (*Building Prototype*)**
  Membangun antarmuka aplikasi menggunakan **Flutter** beserta struktur awal API menggunakan **Laravel** dengan data simulasi (*seeder*).
- **Tahap 4: Evaluasi & Umpan Balik (*Evaluation & Feedback*)**
  Menguji coba tampilan aplikasi di perangkat pengguna (browser/HP) untuk mengevaluasi kemudahan navigasi antara halaman anggota dan bendahara, serta memperbaiki ketidaksesuaian alur input.
- **Tahap 5: Pengembangan Sistem Penuh & Pengujian (*Full System Development & Testing*)**
  Mengintegrasikan seluruh halaman Flutter dengan REST API Laravel dan database MySQL secara menyeluruh, dilanjutkan dengan pengujian fungsional menggunakan **Black-Box Testing**.

### 2. Metode RAD (*Rapid Application Development*) (Fokus pada Kecepatan Pengerjaan Modul)
RAD merupakan turunan yang memadatkan siklus *Waterfall* menjadi 4 fase praktis tanpa mengorbankan dokumentasi laporan:

- **Fase 1: Perencanaan Kebutuhan (*Requirements Planning*)**
  Menentukan ruang lingkup sistem CoCash, aktor pengguna, serta spesifikasi teknis (*client-server* Flutter dan Laravel REST API).
- **Fase 2: Desain Pengguna (*User Design*)**
  Merancang skema database (`pengguna`, `iuran`, `pembayaran`, `kas_masuk`, `kas_keluar`, `notifikasi`, `laporan`), diagram UML, dan desain antarmuka mobile yang responsif.
- **Fase 3: Konstruksi (*Construction*)**
  Membangun kode program secara paralel antara backend (`backend/` Laravel Sanctum + REST API) dan frontend (`frontend/` Flutter), sekaligus melakukan pengujian unit pada setiap modul yang selesai.
- **Fase 4: Implementasi (*Cutover*)**
  Melakukan pengujian menyeluruh (**Black-Box Testing**), *deployment* aplikasi ke perangkat Android/server, serta dokumentasi kode ke repository GitHub.

---

## Tampilan Aplikasi

<p align="center">
  <img width="1919" height="1079" alt="Screenshot 2026-12-04 135105" src="https://github.com/user-attachments/assets/b61a9c99-3915-4e4b-bdc0-23209a18bf73" />
  <br><br>
  <img width="1917" height="1072" alt="Screenshot 2026-12-04 135032" src="https://github.com/user-attachments/assets/e62fd8aa-e001-49ba-81b2-e10023315b24" />
  <br><br>
  <img width="1534" height="1044" alt="Screenshot 2026-12-04 135044" src="https://github.com/user-attachments/assets/fd2d51d2-e806-4c1d-a560-a0dad239077b" />
  <br><br>
  <img width="1919" height="1079" alt="Screenshot 2026-12-04 135055" src="https://github.com/user-attachments/assets/03099b66-d57c-4b8f-81e7-c4600b44596d" />
</p>

---

## Cara Menjalankan Proyek

### 1. Backend (`backend/`)
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate:fresh --seed
php artisan serve --host=0.0.0.0 --port=8000
