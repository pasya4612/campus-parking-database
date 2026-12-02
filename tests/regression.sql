-- Run after seed, on a fresh demo database only. Roll back all test changes.
DELIMITER $$
CREATE PROCEDURE assert_test(IN ok BOOLEAN, IN message VARCHAR(255))
BEGIN
  IF NOT COALESCE(ok,FALSE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=message; END IF;
  SELECT CONCAT('PASS: ',message) AS test_result;
END$$
CREATE PROCEDURE check_rejected(IN which_test INT)
BEGIN
  DECLARE rejected BOOLEAN DEFAULT FALSE;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejected=TRUE;
    IF which_test=1 THEN
      INSERT INTO transaksi_parkir(kendaraan_no_plat,zona_parkir_id_zona,petugas_id_petugas)
      VALUES ('DEMO-M03',2,1);
    ELSEIF which_test=2 THEN
      INSERT INTO transaksi_parkir(kendaraan_no_plat,zona_parkir_id_zona,petugas_id_petugas)
      VALUES ('DEMO-M03',3,1);
    ELSE
      INSERT INTO transaksi_parkir(kendaraan_no_plat,zona_parkir_id_zona,petugas_id_petugas)
      VALUES ('DEMO-M01',1,1);
    END IF;
  END;
  CALL assert_test(rejected,CONCAT('Rejected invalid entry ',which_test));
END$$
DELIMITER ;
START TRANSACTION;
CALL assert_test((SELECT durasi=10 AND tarif=20000 FROM transaksi_parkir WHERE id_transaksi=1),'Rounded duration and rate calculated');
CALL assert_test((SELECT kapasitas=0 FROM zona_parkir WHERE nama_zona='Zona B'),'Two active vehicle entries fill Zona B');
CALL assert_test((SELECT kapasitas=2 FROM zona_parkir WHERE nama_zona='Zona A'),'Available capacity after one active entry');
CALL check_rejected(1);
CALL check_rejected(2);
CALL check_rejected(3);
CALL assert_test((SELECT kapasitas=2 FROM zona_parkir WHERE nama_zona='Zona A'),'Failed duplicate transaction did not consume slot');
UPDATE transaksi_parkir SET waktu_keluar='2026-06-01 10:00:00' WHERE id_transaksi=2;
CALL assert_test((SELECT durasi=1 AND tarif=5000 FROM transaksi_parkir WHERE id_transaksi=2),'Minimum billed hour and frozen entry rate');
CALL assert_test((SELECT kapasitas=1 FROM zona_parkir WHERE nama_zona='Zona B'),'Exit restores slot exactly once');
UPDATE transaksi_parkir SET petugas_id_petugas=1 WHERE id_transaksi=2;
CALL assert_test((SELECT kapasitas=1 FROM zona_parkir WHERE nama_zona='Zona B'),'Other edits do not change capacity');
ROLLBACK;
DROP PROCEDURE check_rejected;
DROP PROCEDURE assert_test;
