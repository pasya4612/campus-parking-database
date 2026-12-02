-- 1. Vehicles still parked
SELECT p.nama_pengguna,k.no_plat,z.nama_zona,t.waktu_masuk
FROM transaksi_parkir t JOIN kendaraan k ON t.kendaraan_no_plat=k.no_plat
JOIN pengguna p ON p.id_pengguna=k.pengguna_id_pengguna JOIN zona_parkir z ON z.id_zona=t.zona_parkir_id_zona
WHERE t.waktu_keluar IS NULL ORDER BY t.waktu_masuk;

-- 2. Completed parking sessions longer than eight hours
SELECT p.nama_pengguna,k.no_plat,t.durasi,t.tarif FROM transaksi_parkir t
JOIN kendaraan k ON t.kendaraan_no_plat=k.no_plat JOIN pengguna p ON p.id_pengguna=k.pengguna_id_pengguna
WHERE t.durasi>8 ORDER BY t.durasi DESC;

-- 3. Attendant activity in Zona B
SELECT p.nama_petugas,t.id_transaksi,t.waktu_masuk,t.waktu_keluar FROM transaksi_parkir t
JOIN zona_parkir z ON z.id_zona=t.zona_parkir_id_zona JOIN petugas p ON p.id_petugas=t.petugas_id_petugas
WHERE z.nama_zona='Zona B' ORDER BY t.waktu_masuk;

-- 4. Vehicle types using each parking zone
SELECT j.nama_jenis,z.nama_zona,COUNT(*) AS transaksi FROM kendaraan k
JOIN jenis_kendaraan j ON j.id_jenis_kendaraan=k.jenis_kendaraan_id_jenis
JOIN transaksi_parkir t ON t.kendaraan_no_plat=k.no_plat JOIN zona_parkir z ON z.id_zona=t.zona_parkir_id_zona
GROUP BY j.nama_jenis,z.nama_zona ORDER BY transaksi DESC;

-- 5. Parking history for a selected owner (synthetic demo)
SELECT p.nama_pengguna,k.no_plat,t.waktu_masuk,t.waktu_keluar FROM pengguna p
JOIN kendaraan k ON k.pengguna_id_pengguna=p.id_pengguna JOIN transaksi_parkir t ON t.kendaraan_no_plat=k.no_plat
WHERE p.id_pengguna=1 ORDER BY t.waktu_masuk DESC;

-- 6. Added portfolio KPI: occupancy by zone
SELECT nama_zona,kapasitas_total,kapasitas AS sisa_slot,kapasitas_total-kapasitas AS slot_terisi,
 ROUND(100*(kapasitas_total-kapasitas)/NULLIF(kapasitas_total,0),2) AS occupancy_pct
FROM zona_parkir ORDER BY occupancy_pct DESC;
