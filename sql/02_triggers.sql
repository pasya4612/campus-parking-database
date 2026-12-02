-- The report uses MAX(id)+1 triggers. AUTO_INCREMENT is used here to avoid
-- conflicting IDs during concurrent inserts; the five business trigger goals are retained.
DELIMITER $$
CREATE TRIGGER t_set_tarif_awal_dan_validasi
BEFORE INSERT ON transaksi_parkir FOR EACH ROW
BEGIN
  DECLARE v_jenis INT DEFAULT NULL;
  DECLARE v_tarif DECIMAL(12,2);
  DECLARE v_zone_type INT DEFAULT NULL;
  IF NEW.waktu_keluar IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='New vehicle entries must have no exit timestamp';
  END IF;
  SELECT k.jenis_kendaraan_id_jenis,j.tarif_per_jam INTO v_jenis,v_tarif
   FROM kendaraan k JOIN jenis_kendaraan j ON j.id_jenis_kendaraan=k.jenis_kendaraan_id_jenis
   WHERE k.no_plat=NEW.kendaraan_no_plat;
  IF v_jenis IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unknown vehicle'; END IF;
  SELECT jenis_kendaraan_id_jenis INTO v_zone_type FROM zona_parkir
   WHERE id_zona=NEW.zona_parkir_id_zona;
  IF v_zone_type IS NULL OR v_zone_type<>v_jenis THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Vehicle type incompatible with zone';
  END IF;
  -- Atomic update reserves a slot. A later failure rolls it back with the insert.
  UPDATE zona_parkir SET kapasitas=kapasitas-1
    WHERE id_zona=NEW.zona_parkir_id_zona AND kapasitas>0 AND jenis_kendaraan_id_jenis=v_jenis;
  IF ROW_COUNT()<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Parking zone full'; END IF;
  SET NEW.tarif=v_tarif; SET NEW.durasi=0;
END$$

CREATE TRIGGER t_hitung_durasi_dan_tarif_keluar
BEFORE UPDATE ON transaksi_parkir FOR EACH ROW
BEGIN
  IF NEW.kendaraan_no_plat<>OLD.kendaraan_no_plat
     OR NEW.zona_parkir_id_zona<>OLD.zona_parkir_id_zona
     OR NEW.waktu_masuk<>OLD.waktu_masuk THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Entry vehicle, zone and timestamp cannot be edited';
  END IF;
  IF OLD.waktu_keluar IS NOT NULL AND NOT(NEW.waktu_keluar <=> OLD.waktu_keluar) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed parking transaction cannot be reopened or re-dated';
  END IF;
  IF OLD.waktu_keluar IS NULL AND NEW.waktu_keluar IS NOT NULL THEN
    IF NEW.waktu_keluar<OLD.waktu_masuk THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Exit may not precede entry';
    END IF;
    SET NEW.durasi=GREATEST(1,CEIL(TIMESTAMPDIFF(SECOND,OLD.waktu_masuk,NEW.waktu_keluar)/3600.0));
    SET NEW.tarif=NEW.durasi*OLD.tarif;
  ELSE
    SET NEW.durasi=OLD.durasi;
    SET NEW.tarif=OLD.tarif;
  END IF;
END$$

CREATE TRIGGER t_tambah_kapasitas_zona
AFTER UPDATE ON transaksi_parkir FOR EACH ROW
BEGIN
  IF OLD.waktu_keluar IS NULL AND NEW.waktu_keluar IS NOT NULL THEN
    UPDATE zona_parkir SET kapasitas=kapasitas+1 WHERE id_zona=NEW.zona_parkir_id_zona;
  END IF;
END$$

CREATE TRIGGER t_cegah_hapus_aktif
BEFORE DELETE ON transaksi_parkir FOR EACH ROW
BEGIN
  IF OLD.waktu_keluar IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Close active parking transaction before deleting';
  END IF;
END$$
DELIMITER ;
