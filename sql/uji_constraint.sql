-- Setiap perintah di bawah HARUS ditolak. Jalankan satu per satu saat video,
-- atau sekaligus: mysql -u root -p --force < sql/uji_constraint.sql
USE db_uas_202512042;

-- 1. FOREIGN KEY: nasabah 99 tidak ada (ERROR 1452)
INSERT INTO transaksi_setoran (id_nasabah, id_petugas) VALUES (99, 1);

-- 2. CHECK: berat negatif (ERROR 3819)
INSERT INTO detail_setoran VALUES (1, 3, -2.00, 1500);

-- 3. CHECK: kategori di luar pilihan (ERROR 3819)
INSERT INTO jenis_sampah (nama_jenis, kategori, harga_per_kg) VALUES ('Baterai','B3',1000);

-- 4. UNIQUE: nomor HP sudah dipakai (ERROR 1062)
INSERT INTO nasabah (nama, no_hp, alamat) VALUES ('Nasabah Ganda','081200000001','Jl. Uji');

-- 5. NOT NULL: nama kosong (ERROR 1048)
INSERT INTO nasabah (nama, no_hp, alamat) VALUES (NULL,'081299999999','Jl. Uji');

-- 6. ON DELETE RESTRICT: nasabah masih punya transaksi (ERROR 1451)
DELETE FROM nasabah WHERE id_nasabah = 1;
