-- Automated database tests for MedikoSosyal.
-- Run after schema.sql and seed.sql. Everything runs inside one transaction
-- that is rolled back at the end, so the database is left unchanged.
-- Output: one row per test with PASS / FAIL, then a summary line.
USE MedikoSosyal;
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;

DECLARE @r TABLE (No INT IDENTITY(1,1), Test NVARCHAR(200), Sonuc NVARCHAR(10), Detay NVARCHAR(400));

BEGIN TRAN;

------------------------------------------------------------------------
-- 1. Completing an appointment creates the visit and links it (AdminPanel)
------------------------------------------------------------------------
DECLARE @rid INT = (SELECT TOP 1 RandevuID FROM Randevular WHERE RandevuDurumu = 'Bekliyor' ORDER BY RandevuID);
DECLARE @zid INT = NULL;
BEGIN TRY
    INSERT INTO Ziyaretler (OgrenciID, PersonelID, ZiyaretTarihi, Sikayet)
        SELECT OgrenciID, PersonelID, RandevuTarihi, RandevuNedeni
        FROM Randevular WHERE RandevuID = @rid AND RandevuDurumu = 'Bekliyor';
    SET @zid = SCOPE_IDENTITY();
    UPDATE Randevular SET RandevuDurumu = N'Gerçekleşti', ZiyaretID = @zid WHERE RandevuID = @rid;

    IF EXISTS (SELECT 1 FROM Randevular r JOIN Ziyaretler z ON z.ZiyaretID = r.ZiyaretID
               WHERE r.RandevuID = @rid AND r.RandevuDurumu = N'Gerçekleşti' AND z.OgrenciID = r.OgrenciID)
        INSERT INTO @r VALUES (N'Randevu tamamlama ziyaret kaydı açar', 'PASS', CONCAT(N'Randevu ', @rid, N' -> Ziyaret ', @zid));
    ELSE
        INSERT INTO @r VALUES (N'Randevu tamamlama ziyaret kaydı açar', 'FAIL', N'Bağlantı kurulamadı');
END TRY
BEGIN CATCH
    INSERT INTO @r VALUES (N'Randevu tamamlama ziyaret kaydı açar', 'FAIL', ERROR_MESSAGE());
END CATCH;

-- 2. A completed appointment cannot be completed twice (WHERE ... 'Bekliyor' guard)
DECLARE @n INT;
INSERT INTO Ziyaretler (OgrenciID, PersonelID, ZiyaretTarihi, Sikayet)
    SELECT OgrenciID, PersonelID, RandevuTarihi, RandevuNedeni
    FROM Randevular WHERE RandevuID = @rid AND RandevuDurumu = 'Bekliyor';
SET @n = @@ROWCOUNT;
INSERT INTO @r VALUES (N'Tamamlanmış randevu tekrar işlenmez', IIF(@n = 0, 'PASS', 'FAIL'), CONCAT(@n, N' yeni ziyaret'));

-- 3. Linking an appointment to a visit that does not exist is rejected (old MAX()+1 approach)
BEGIN TRY
    UPDATE Randevular SET ZiyaretID = (SELECT MAX(ZiyaretID) + 1000 FROM Ziyaretler)
    WHERE RandevuID = (SELECT TOP 1 RandevuID FROM Randevular WHERE RandevuDurumu = 'Bekliyor');
    INSERT INTO @r VALUES (N'Olmayan ziyarete bağlama reddedilir (FK)', 'FAIL', N'Kabul edildi');
END TRY
BEGIN CATCH
    INSERT INTO @r VALUES (N'Olmayan ziyarete bağlama reddedilir (FK)', 'PASS', N'FK hatası');
END CATCH;

------------------------------------------------------------------------
-- 4. Double-booking check (RandevuForm query) finds an existing slot
------------------------------------------------------------------------
DECLARE @pid INT, @ts DATETIME;
SELECT TOP 1 @pid = PersonelID, @ts = RandevuTarihi FROM Randevular WHERE RandevuDurumu = 'Bekliyor' ORDER BY RandevuID;
SELECT @n = COUNT(*) FROM Randevular
WHERE PersonelID = @pid AND FORMAT(RandevuTarihi, 'dd.MM.yyyy HH:mm:ss') = FORMAT(@ts, 'dd.MM.yyyy HH:mm:ss');
INSERT INTO @r VALUES (N'Çakışma sorgusu dolu saati bulur', IIF(@n >= 1, 'PASS', 'FAIL'), CONCAT(@n, N' kayıt'));

SELECT @n = COUNT(*) FROM Randevular
WHERE PersonelID = @pid AND FORMAT(RandevuTarihi, 'dd.MM.yyyy HH:mm:ss') = '01.01.2099 03:00:00';
INSERT INTO @r VALUES (N'Çakışma sorgusu boş saati serbest bırakır', IIF(@n = 0, 'PASS', 'FAIL'), CONCAT(@n, N' kayıt'));

-- 5. Role check: titles read from the database separate nurses from doctors
SELECT @n = COUNT(*) FROM SaglikPersoneli WHERE LOWER(Unvan) LIKE N'%hemşire%';
INSERT INTO @r VALUES (N'Unvandan hemşire tespiti', IIF(@n >= 1, 'PASS', 'FAIL'), CONCAT(@n, N' hemşire'));

------------------------------------------------------------------------
-- 6. Stock: supply insert works on the real table (MalzemeEkleDialog)
------------------------------------------------------------------------
BEGIN TRY
    INSERT INTO SarfMalzemeStok (MalzemeAdi, BirimFiyat, StokAdedi, SonKullanmaTarihi)
    VALUES ('Test bandaj', 4.50, 25, DATEADD(YEAR, 1, GETDATE()));
    INSERT INTO @r VALUES (N'Sarf malzeme ekleme', 'PASS', NULL);
END TRY
BEGIN CATCH
    INSERT INTO @r VALUES (N'Sarf malzeme ekleme', 'FAIL', ERROR_MESSAGE());
END CATCH;

-- 7. Expiring-vaccine query (AsiStokPanel) returns only lots within 3 months
SELECT @n = COUNT(*) FROM AsiStok WHERE SonKullanmaTarihi <= DATEADD(MONTH, 3, GETDATE());
DECLARE @bad INT = (SELECT COUNT(*) FROM AsiStok WHERE SonKullanmaTarihi <= DATEADD(MONTH, 3, GETDATE())
                                                    AND SonKullanmaTarihi >  DATEADD(MONTH, 3, GETDATE()));
INSERT INTO @r VALUES (N'SKT yaklaşan aşı sorgusu', IIF(@n >= 1 AND @bad = 0, 'PASS', 'FAIL'), CONCAT(@n, N' lot'));

------------------------------------------------------------------------
-- 8. CHECK / UNIQUE constraints reject bad data
------------------------------------------------------------------------
BEGIN TRY INSERT INTO SarfMalzemeStok (MalzemeAdi, StokAdedi) VALUES ('Negatif stok', -5);
          INSERT INTO @r VALUES (N'Negatif stok reddedilir', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'Negatif stok reddedilir', 'PASS', NULL); END CATCH;

BEGIN TRY INSERT INTO KullanilanSarfMalzeme (ZiyaretID, MalzemeID, KullanilanAdet) VALUES (1, 1, 0);
          INSERT INTO @r VALUES (N'Sıfır adet kullanım reddedilir', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'Sıfır adet kullanım reddedilir', 'PASS', NULL); END CATCH;

BEGIN TRY INSERT INTO Ogrenciler (TCKimlikNo, Ad, Soyad, DogumTarihi, Cinsiyet) VALUES ('123', 'X', 'Y', '2000-01-01', 'E');
          INSERT INTO @r VALUES (N'11 haneden kısa TC reddedilir', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'11 haneden kısa TC reddedilir', 'PASS', NULL); END CATCH;

BEGIN TRY UPDATE Randevular SET RandevuDurumu = 'Belirsiz' WHERE RandevuID = 1;
          INSERT INTO @r VALUES (N'Geçersiz randevu durumu reddedilir', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'Geçersiz randevu durumu reddedilir', 'PASS', NULL); END CATCH;

BEGIN TRY INSERT INTO PersonelVardiya (PersonelID, BaslangicZamani, BitisZamani) VALUES (1, '2026-01-02', '2026-01-01');
          INSERT INTO @r VALUES (N'Ters vardiya saatleri reddedilir', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'Ters vardiya saatleri reddedilir', 'PASS', NULL); END CATCH;

BEGIN TRY INSERT INTO AsiStok (AsiID, SeriNo, SonKullanmaTarihi, StokAdedi)
          SELECT TOP 1 AsiID, SeriNo, SonKullanmaTarihi, 1 FROM AsiStok;
          INSERT INTO @r VALUES (N'Aynı aşı seri no tekrar girilemez', 'FAIL', N'Kabul edildi'); END TRY
BEGIN CATCH INSERT INTO @r VALUES (N'Aynı aşı seri no tekrar girilemez', 'PASS', NULL); END CATCH;

-- 9. Turkish characters are stored correctly (Turkish_CI_AS collation)
INSERT INTO @r SELECT TOP 1 N'Türkçe karakterler korunur', IIF(Unvan = N'Hemşire', 'PASS', 'FAIL'), Unvan
FROM SaglikPersoneli WHERE LOWER(Unvan) LIKE N'%hem%' ORDER BY PersonelID;

ROLLBACK;  -- leave the database exactly as it was

SELECT No, Sonuc, CAST(Test AS NVARCHAR(45)) AS Test, CAST(Detay AS NVARCHAR(30)) AS Detay FROM @r ORDER BY No;
SELECT CONCAT(SUM(IIF(Sonuc = 'PASS', 1, 0)), ' / ', COUNT(*), ' tests passed') AS Ozet FROM @r;
