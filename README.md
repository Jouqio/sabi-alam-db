# SABI ALAM DB

Database MySQL untuk pengelolaan bank sampah: mencatat nasabah, petugas, jenis sampah, dan transaksi setoran.

**UAS Sistem Basisdata** · Syauqi Nuzul Abdi (202512042) · Teknik Informatika, STITEK Bontang

## ERD

![ERD Bank Sampah](erd/erd.png)

| Tabel | Isi |
|---|---|
| `nasabah` | Data penyetor |
| `petugas` | Data penimbang |
| `jenis_sampah` | Jenis, kategori, dan harga per kg |
| `transaksi_setoran` | Siapa menyetor, kepada siapa, kapan |
| `detail_setoran` | Berat dan harga tiap jenis dalam satu transaksi |

Relasi M:N antara `transaksi_setoran` dan `jenis_sampah` dipecah melalui `detail_setoran`.

## Normalisasi

- **1NF:** setiap kolom bernilai tunggal; tiap jenis sampah menjadi satu baris detail.
- **2NF:** `berat_kg` dan `harga_per_kg` bergantung pada seluruh kunci (`id_transaksi`, `id_jenis`).
- **3NF:** tidak ada ketergantungan transitif. Total dan subtotal dihitung lewat query.
- `harga_per_kg` disimpan di detail agar riwayat tidak berubah saat harga naik.

## Cara Menjalankan

Butuh MySQL 8.0.16 atau lebih baru. Buka terminal di folder proyek:

```bash
mysql -u root -p
```

```sql
SOURCE sql/db_uas_202512042.sql;
SOURCE sql/uji_constraint.sql;
```

Skrip pertama membuat ulang database `db_uas_202512042`. Semua perintah di skrip kedua memang harus ditolak.

## Query Laporan

| No | Laporan | Teknik |
|---|---|---|
| 1 | Rincian setoran anorganik Desember 2026 | JOIN, WHERE, ORDER BY |
| 2 | Nasabah dengan tabungan minimal Rp30.000 | SUM, COUNT, HAVING |
| 3 | Jenis sampah terkumpul lebih dari 10 kg | SUM, AVG, MAX, HAVING |
| 4 | Transaksi di atas rata-rata | VIEW, subquery |
| 5 | Nasabah yang belum pernah menyetor | NOT EXISTS |

## Struktur

```text
erd/      Diagram ERD dan file sumbernya
sql/      Skrip database dan uji constraint
hasil/    Output eksekusi dari MySQL 8
```

Data nasabah dan petugas pada proyek ini fiktif.