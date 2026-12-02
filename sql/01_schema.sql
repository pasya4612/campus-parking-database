-- MySQL/MariaDB, six main entities from the campus parking coursework.
CREATE TABLE pengguna (
 id_pengguna INT AUTO_INCREMENT PRIMARY KEY,
 nama_pengguna VARCHAR(100) NOT NULL,
 no_telepon VARCHAR(25)
) ENGINE=InnoDB;
CREATE TABLE jenis_kendaraan (
 id_jenis_kendaraan INT AUTO_INCREMENT PRIMARY KEY,
 nama_jenis VARCHAR(30) NOT NULL UNIQUE,
 tarif_per_jam DECIMAL(12,2) NOT NULL CHECK (tarif_per_jam >= 0)
) ENGINE=InnoDB;
CREATE TABLE petugas (
 id_petugas INT AUTO_INCREMENT PRIMARY KEY,
 nama_petugas VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE kendaraan (
 no_plat VARCHAR(20) PRIMARY KEY,
 no_rangka VARCHAR(40) NOT NULL UNIQUE,
 jenis_kendaraan_id_jenis INT NOT NULL,
 pengguna_id_pengguna INT NOT NULL,
 FOREIGN KEY (jenis_kendaraan_id_jenis) REFERENCES jenis_kendaraan(id_jenis_kendaraan),
 FOREIGN KEY (pengguna_id_pengguna) REFERENCES pengguna(id_pengguna)
) ENGINE=InnoDB;
CREATE TABLE zona_parkir (
 id_zona INT AUTO_INCREMENT PRIMARY KEY,
 nama_zona VARCHAR(60) NOT NULL UNIQUE,
 kapasitas_total INT NOT NULL CHECK (kapasitas_total >= 0),
 kapasitas INT NOT NULL CHECK (kapasitas BETWEEN 0 AND kapasitas_total),
 jenis_kendaraan_id_jenis INT NOT NULL,
 FOREIGN KEY (jenis_kendaraan_id_jenis) REFERENCES jenis_kendaraan(id_jenis_kendaraan)
) ENGINE=InnoDB;
CREATE TABLE transaksi_parkir (
 id_transaksi INT AUTO_INCREMENT PRIMARY KEY,
 waktu_masuk DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 waktu_keluar DATETIME NULL,
 durasi INT NOT NULL DEFAULT 0 CHECK (durasi >= 0),
 tarif DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (tarif >= 0),
 kendaraan_no_plat VARCHAR(20) NOT NULL,
 zona_parkir_id_zona INT NOT NULL,
 petugas_id_petugas INT NOT NULL,
 active_vehicle VARCHAR(20) GENERATED ALWAYS AS (CASE WHEN waktu_keluar IS NULL THEN kendaraan_no_plat ELSE NULL END) STORED,
 UNIQUE KEY uq_active_vehicle (active_vehicle),
 FOREIGN KEY (kendaraan_no_plat) REFERENCES kendaraan(no_plat),
 FOREIGN KEY (zona_parkir_id_zona) REFERENCES zona_parkir(id_zona),
 FOREIGN KEY (petugas_id_petugas) REFERENCES petugas(id_petugas),
 CHECK (waktu_keluar IS NULL OR waktu_keluar >= waktu_masuk),
 INDEX idx_parkir_zona_keluar (zona_parkir_id_zona, waktu_keluar),
 INDEX idx_parkir_kendaraan (kendaraan_no_plat, waktu_masuk)
) ENGINE=InnoDB;
