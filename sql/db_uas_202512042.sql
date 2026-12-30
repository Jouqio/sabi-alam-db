-- UAS Sistem Basisdata - Sistem Pengelolaan Bank Sampah
-- Syauqi Nuzul Abdi - 202512042
-- MySQL 8.0.16+ (CHECK constraint diberlakukan)
-- Jalankan: mysql -u root -p < sql/db_uas_202512042.sql

DROP DATABASE IF EXISTS db_uas_202512042;
CREATE DATABASE db_uas_202512042 CHARACTER SET utf8mb4;
USE db_uas_202512042;

-- ========== DDL ==========
CREATE TABLE nasabah (
    id_nasabah INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama       VARCHAR(100) NOT NULL,
    no_hp      VARCHAR(15)  NOT NULL,
    alamat     VARCHAR(150) NOT NULL,
    tgl_daftar DATE         NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT uq_nasabah_hp UNIQUE (no_hp),
    CONSTRAINT chk_nasabah_hp CHECK (no_hp REGEXP '^[0-9]{9,15}$')
);

CREATE TABLE petugas (
    id_petugas INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama       VARCHAR(100) NOT NULL,
    no_hp      VARCHAR(15)  NOT NULL,
    shift      VARCHAR(5)   NOT NULL DEFAULT 'Pagi',
    CONSTRAINT uq_petugas_hp UNIQUE (no_hp),
    CONSTRAINT chk_petugas_hp CHECK (no_hp REGEXP '^[0-9]{9,15}$'),
    CONSTRAINT chk_petugas_shift CHECK (shift IN ('Pagi','Siang'))
);

CREATE TABLE jenis_sampah (
    id_jenis     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama_jenis   VARCHAR(60)  NOT NULL,
    kategori     VARCHAR(10)  NOT NULL,
    harga_per_kg INT UNSIGNED NOT NULL,
    CONSTRAINT uq_jenis_nama UNIQUE (nama_jenis),
    CONSTRAINT chk_jenis_kategori CHECK (kategori IN ('Organik','Anorganik')),
    CONSTRAINT chk_jenis_harga CHECK (harga_per_kg > 0)
);

CREATE TABLE transaksi_setoran (
    id_transaksi INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_nasabah   INT UNSIGNED NOT NULL,
    id_petugas   INT UNSIGNED NOT NULL,
    tgl_setor    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transaksi_nasabah FOREIGN KEY (id_nasabah)
        REFERENCES nasabah (id_nasabah) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_petugas FOREIGN KEY (id_petugas)
        REFERENCES petugas (id_petugas) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Tabel penghubung M:N antara transaksi_setoran dan jenis_sampah
CREATE TABLE detail_setoran (
    id_transaksi INT UNSIGNED NOT NULL,
    id_jenis     INT UNSIGNED NOT NULL,
    berat_kg     DECIMAL(6,2) NOT NULL,
    harga_per_kg INT UNSIGNED NOT NULL COMMENT 'harga yang berlaku saat transaksi',
    PRIMARY KEY (id_transaksi, id_jenis),
    CONSTRAINT fk_detail_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES transaksi_setoran (id_transaksi) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_jenis FOREIGN KEY (id_jenis)
        REFERENCES jenis_sampah (id_jenis) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_detail_berat CHECK (berat_kg > 0),
    CONSTRAINT chk_detail_harga CHECK (harga_per_kg > 0)
);

-- ========== DML: data contoh (fiktif) ==========
INSERT INTO nasabah (nama, no_hp, alamat, tgl_daftar) VALUES
('Sari Dewi','081200000001','Jl. Melati 1','2026-10-05'),
('Budi Santoso','081200000002','Jl. Kenanga 4','2026-10-07'),
('Rina Lestari','081200000003','Jl. Anggrek 9','2026-10-12'),
('Andi Pratama','081200000004','Jl. Mawar 2','2026-10-20'),
('Ahmad Fauzi','081200000005','Jl. Cempaka 7','2026-11-02'),
('Dewi Anggraini','081200000006','Jl. Flamboyan 3','2026-11-09'),
('Eko Prasetyo','081200000007','Jl. Teratai 5','2026-11-15'),
('Fitri Handayani','081200000008','Jl. Dahlia 8','2026-11-21');

INSERT INTO petugas (nama, no_hp, shift) VALUES
('Joko Widodo Putra','082100000001','Pagi'),
('Maya Sari','082100000002','Siang'),
('Rudi Hartono','082100000003','Pagi'),
('Lina Marlina','082100000004','Siang'),
('Agus Salim','082100000005','Pagi');

INSERT INTO jenis_sampah (nama_jenis, kategori, harga_per_kg) VALUES
('Botol plastik','Anorganik',3000),
('Kardus','Anorganik',2000),
('Kertas','Anorganik',1500),
('Kaleng','Anorganik',4000),
('Sisa sayur dan buah','Organik',500),
('Daun kering','Organik',400),
('Ampas tahu','Organik',700);

INSERT INTO transaksi_setoran (id_nasabah, id_petugas, tgl_setor) VALUES
(1,1,'2026-12-01 08:15:00'),
(2,2,'2026-12-02 13:40:00'),
(3,3,'2026-12-05 09:05:00'),
(4,1,'2026-12-08 10:20:00'),
(5,4,'2026-12-11 14:10:00'),
(1,5,'2026-12-15 08:45:00'),
(6,2,'2026-12-18 15:00:00'),
(2,3,'2026-12-21 09:30:00'),
(7,1,'2026-12-23 10:55:00'),
(1,2,'2026-12-28 13:25:00');
-- Nasabah 8 (Fitri) sengaja belum pernah menyetor.

INSERT INTO detail_setoran (id_transaksi, id_jenis, berat_kg, harga_per_kg) VALUES
(1,1,12.00,3000),(1,2,5.00,2000),
(2,5,10.00,500),(2,6,4.00,400),
(3,6,6.50,400),(3,3,3.00,1500),
(4,2,15.00,2000),(4,4,2.00,4000),
(5,1,11.00,3000),
(6,4,3.50,4000),(6,1,4.00,3000),
(7,5,8.00,500),(7,7,6.00,700),
(8,2,18.00,2000),(8,3,7.00,1500),
(9,1,2.50,3000),
(10,4,5.00,4000),(10,2,9.00,2000);

-- ========== VIEW ==========
-- Total dan subtotal tidak disimpan di tabel; dihitung di sini.
CREATE VIEW v_rekap_transaksi AS
SELECT t.id_transaksi, t.tgl_setor, t.id_nasabah, n.nama AS nasabah, p.nama AS petugas,
       SUM(d.berat_kg) AS total_kg,
       ROUND(SUM(d.berat_kg * d.harga_per_kg)) AS total_nilai
FROM transaksi_setoran t
JOIN nasabah n        ON n.id_nasabah = t.id_nasabah
JOIN petugas p        ON p.id_petugas = t.id_petugas
JOIN detail_setoran d ON d.id_transaksi = t.id_transaksi
GROUP BY t.id_transaksi, t.tgl_setor, t.id_nasabah, n.nama, p.nama;

-- ========== QUERY LAPORAN ==========
-- Q1: Rincian setoran anorganik bulan Desember (JOIN 5 tabel, WHERE, ORDER BY)
SELECT t.tgl_setor, n.nama AS nasabah, p.nama AS petugas, j.nama_jenis,
       d.berat_kg, ROUND(d.berat_kg * d.harga_per_kg) AS subtotal
FROM detail_setoran d
JOIN transaksi_setoran t ON t.id_transaksi = d.id_transaksi
JOIN nasabah n           ON n.id_nasabah = t.id_nasabah
JOIN petugas p           ON p.id_petugas = t.id_petugas
JOIN jenis_sampah j      ON j.id_jenis = d.id_jenis
WHERE j.kategori = 'Anorganik'
  AND t.tgl_setor >= '2026-12-01' AND t.tgl_setor < '2027-01-01'
ORDER BY t.tgl_setor, subtotal DESC;

-- Q2: Nasabah dengan tabungan minimal Rp30.000 (SUM, COUNT, GROUP BY, HAVING)
SELECT n.id_nasabah, n.nama,
       COUNT(DISTINCT t.id_transaksi) AS jumlah_setor,
       SUM(d.berat_kg) AS total_kg,
       ROUND(SUM(d.berat_kg * d.harga_per_kg)) AS total_tabungan
FROM nasabah n
JOIN transaksi_setoran t ON t.id_nasabah = n.id_nasabah
JOIN detail_setoran d    ON d.id_transaksi = t.id_transaksi
GROUP BY n.id_nasabah, n.nama
HAVING total_tabungan >= 30000
ORDER BY total_tabungan DESC;

-- Q3: Jenis sampah yang terkumpul lebih dari 10 kg (SUM, AVG, MAX, HAVING)
SELECT j.nama_jenis, j.kategori,
       SUM(d.berat_kg) AS total_kg,
       ROUND(AVG(d.berat_kg), 2) AS rata_kg,
       MAX(d.berat_kg) AS setoran_terberat
FROM jenis_sampah j
JOIN detail_setoran d ON d.id_jenis = j.id_jenis
GROUP BY j.id_jenis, j.nama_jenis, j.kategori
HAVING total_kg > 10
ORDER BY total_kg DESC;

-- Q4: Transaksi bernilai di atas rata-rata (VIEW + subquery)
SELECT id_transaksi, nasabah, petugas, total_kg, total_nilai
FROM v_rekap_transaksi
WHERE total_nilai > (SELECT AVG(total_nilai) FROM v_rekap_transaksi)
ORDER BY total_nilai DESC;

-- Q5: Nasabah yang belum pernah menyetor (subquery NOT EXISTS)
SELECT n.id_nasabah, n.nama, n.no_hp, n.tgl_daftar
FROM nasabah n
WHERE NOT EXISTS (SELECT 1 FROM transaksi_setoran t WHERE t.id_nasabah = n.id_nasabah)
ORDER BY n.tgl_daftar;
