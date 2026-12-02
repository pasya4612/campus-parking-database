-- Entirely synthetic example data. Run after triggers on a new empty demo database.
INSERT INTO jenis_kendaraan(nama_jenis,tarif_per_jam) VALUES ('Motor',2000),('Mobil',5000);
INSERT INTO pengguna(nama_pengguna,no_telepon) VALUES ('Budi Demo',NULL),('Sari Demo',NULL),('Dimas Demo',NULL),('Nadia Demo',NULL);
INSERT INTO petugas(nama_petugas) VALUES ('Petugas Demo 1'),('Petugas Demo 2');
INSERT INTO kendaraan(no_plat,no_rangka,jenis_kendaraan_id_jenis,pengguna_id_pengguna) VALUES
 ('DEMO-M01','FRAME-DEMO-1',1,1),('DEMO-M02','FRAME-DEMO-2',1,2),
 ('DEMO-C01','FRAME-DEMO-3',2,3),('DEMO-C02','FRAME-DEMO-4',2,4),
 ('DEMO-M03','FRAME-DEMO-5',1,1);
INSERT INTO zona_parkir(nama_zona,kapasitas_total,kapasitas,jenis_kendaraan_id_jenis) VALUES
 ('Zona A',3,3,1),('Zona B',2,2,2),('Zona C',1,1,1);
INSERT INTO transaksi_parkir(waktu_masuk,kendaraan_no_plat,zona_parkir_id_zona,petugas_id_petugas) VALUES
 ('2026-06-01 07:00:00','DEMO-M01',1,1),('2026-06-01 09:30:00','DEMO-C01',2,2),('2026-06-01 11:00:00','DEMO-M02',3,1);
UPDATE transaksi_parkir SET waktu_keluar='2026-06-01 16:15:00' WHERE id_transaksi=1;
INSERT INTO transaksi_parkir(waktu_masuk,kendaraan_no_plat,zona_parkir_id_zona,petugas_id_petugas) VALUES
 ('2026-06-02 14:00:00','DEMO-M01',1,1),('2026-06-02 14:30:00','DEMO-C02',2,2);
