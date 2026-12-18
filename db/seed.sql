-- Synthetic demo data for MedikoSosyal. Every person, ID number, phone and e-mail here is made up.
-- Run after schema.sql on an empty database (IDENTITY columns start at 1).
USE MedikoSosyal;
GO

INSERT INTO PersonelTipleri (TipAdi) VALUES (N'Doktor'), (N'Hemşire'), (N'İdari');

-- PersonelID 1-2 doctors, 3-4 nurses (vaccinations are only allowed for nurses)
INSERT INTO SaglikPersoneli (TCKimlikNo, Ad, Soyad, Unvan, Telefon, Eposta, PersonelTipiID) VALUES
('90000000001', 'Ayse',   'Ornek',  'Pratisyen Hekim', '0500 000 0001', 'ayse.ornek@example.edu.tr',   1),
('90000000002', 'Mehmet', 'Deneme', 'Pratisyen Hekim', '0500 000 0002', 'mehmet.deneme@example.edu.tr', 1),
('90000000003', 'Zeynep', 'Test',   N'Hemşire',        '0500 000 0003', 'zeynep.test@example.edu.tr',   2),
('90000000004', 'Elif',   'Demo',   N'Hemşire',        '0500 000 0004', 'elif.demo@example.edu.tr',     2);

INSERT INTO Ogrenciler (TCKimlikNo, Ad, Soyad, DogumTarihi, Cinsiyet, Telefon, Eposta, Bolum) VALUES
('10000000001', 'Ali',    'Yildiz',  '2003-04-12', 'E', '0500 100 0001', 'ali.yildiz@ogr.example.edu.tr',    'Endustri Muhendisligi'),
('10000000002', 'Selin',  'Kaya',    '2004-09-03', 'K', '0500 100 0002', 'selin.kaya@ogr.example.edu.tr',    'Bilgisayar Muhendisligi'),
('10000000003', 'Emre',   'Aydin',   '2002-01-27', 'E', '0500 100 0003', 'emre.aydin@ogr.example.edu.tr',    'Mimarlik'),
('10000000004', 'Deniz',  'Sahin',   '2003-11-15', 'K', '0500 100 0004', 'deniz.sahin@ogr.example.edu.tr',   'Fizik'),
('10000000005', 'Can',    'Ozturk',  '2004-06-30', 'E', '0500 100 0005', 'can.ozturk@ogr.example.edu.tr',    'Elektrik-Elektronik Muhendisligi'),
('10000000006', 'Ece',    'Arslan',  '2003-02-19', 'K', '0500 100 0006', 'ece.arslan@ogr.example.edu.tr',    'Istatistik'),
('10000000007', 'Burak',  'Celik',   '2002-08-08', 'E', '0500 100 0007', 'burak.celik@ogr.example.edu.tr',   'Makine Muhendisligi'),
('10000000008', 'Irem',   'Koc',     '2004-12-01', 'K', '0500 100 0008', 'irem.koc@ogr.example.edu.tr',      'Kimya'),
('10000000009', 'Kerem',  'Polat',   '2003-05-22', 'E', '0500 100 0009', 'kerem.polat@ogr.example.edu.tr',   'Insaat Muhendisligi'),
('10000000010', 'Naz',    'Erdem',   '2004-03-14', 'K', '0500 100 0010', 'naz.erdem@ogr.example.edu.tr',     'Matematik');

-- Passwords are placeholders, not real hashes. A production system must store salted hashes.
INSERT INTO Kullanici (KullaniciAdi, Sifre, Rol) VALUES
(N'admin',      N'<demo-placeholder>', N'Admin'),
(N'yonetici',   N'<demo-placeholder>', N'Yönetici'),
(N'personel01', N'<demo-placeholder>', N'Personel');

INSERT INTO IslemLog (KullaniciID, IslemAciklamasi) VALUES
(1, N'Sisteme giriş'), (2, N'Stok raporu görüntülendi');

INSERT INTO ZiyaretTurleri (ZiyaretTuruAdi) VALUES (N'Muayene'), (N'Aşı'), (N'Kontrol'), (N'Acil');

INSERT INTO Hastaliklar (HastalikAdi, ICD10Kodu) VALUES
(N'Akut nazofarenjit (soğuk algınlığı)', N'J00'),
(N'Akut tonsillit',                       N'J03.9'),
(N'Gerilim tipi baş ağrısı',              N'G44.2'),
(N'Gastroenterit',                        N'A09'),
(N'Bel ağrısı',                           N'M54.5');

INSERT INTO Ilaclar (BarkodNo, IlacAdi, Formu) VALUES
('8690000000011', 'Parasetamol 500 mg',  'Tablet'),
('8690000000028', 'Ibuprofen 400 mg',    'Tablet'),
('8690000000035', 'Amoksisilin 1000 mg', 'Tablet'),
('8690000000042', 'Oral rehidrasyon tozu','Toz'),
('8690000000059', 'Tuzlu su burun spreyi','Sprey');

INSERT INTO Asilar (AsiAdi) VALUES ('Tetanoz-Difteri (Td)'), ('Hepatit B'), ('Grip (Influenza)');

-- Some lots expire within 3 months so the "expiring soon" screen has something to show.
INSERT INTO AsiStok (AsiID, SeriNo, SonKullanmaTarihi, StokAdedi) VALUES
(1, 'TD-2025-001',  CAST(DATEADD(MONTH, 2,  GETDATE()) AS DATE), 40),
(1, 'TD-2026-002',  CAST(DATEADD(MONTH, 14, GETDATE()) AS DATE), 120),
(2, 'HEPB-2025-01', CAST(DATEADD(MONTH, 1,  GETDATE()) AS DATE), 15),
(2, 'HEPB-2026-02', CAST(DATEADD(MONTH, 18, GETDATE()) AS DATE), 80),
(3, 'FLU-2026-01',  CAST(DATEADD(MONTH, 6,  GETDATE()) AS DATE), 200);

INSERT INTO TahlilTurleri (TahlilKodu, TahlilAdi) VALUES
('HMG', 'Tam kan sayimi'), ('CRP', 'C-reaktif protein'), ('GLU', 'Aclik kan sekeri'), ('TIT', 'Tam idrar tahlili');

INSERT INTO SarfMalzemeStok (MalzemeAdi, BirimFiyat, StokAdedi, SonKullanmaTarihi) VALUES
('Enjektor 5 ml',      2.50, 500, CAST(DATEADD(YEAR, 2, GETDATE()) AS DATE)),
('Steril gazli bez',   1.20, 300, CAST(DATEADD(YEAR, 3, GETDATE()) AS DATE)),
('Alkollu pamuk',      0.40, 1000, CAST(DATEADD(YEAR, 1, GETDATE()) AS DATE)),
('Eldiven (M)',        0.90, 800, CAST(DATEADD(YEAR, 2, GETDATE()) AS DATE)),
('Flaster',            3.75, 150, CAST(DATEADD(YEAR, 2, GETDATE()) AS DATE));

-- Completed visits (ZiyaretID 1-4)
INSERT INTO Ziyaretler (OgrenciID, PersonelID, ZiyaretTarihi, Sikayet, Teshis, Tedavi, ZiyaretTuruID) VALUES
(1, 1, DATEADD(MINUTE, 570, CAST(CAST(DATEADD(DAY, -20, GETDATE()) AS DATE) AS DATETIME)), 'Bogaz agrisi, ates',  'Akut tonsillit',  'Antibiyotik, istirahat', 1),
(2, 3, DATEADD(MINUTE, 600, CAST(CAST(DATEADD(DAY, -15, GETDATE()) AS DATE) AS DATETIME)), 'Tetanoz asisi',        NULL,              'Td asisi uygulandi',     2),
(3, 2, DATEADD(MINUTE, 675, CAST(CAST(DATEADD(DAY, -10, GETDATE()) AS DATE) AS DATETIME)), 'Bas agrisi',           'Gerilim tipi bas agrisi', 'Analjezik',     1),
(4, 1, DATEADD(MINUTE, 840, CAST(CAST(DATEADD(DAY, -5, GETDATE()) AS DATE) AS DATETIME)), 'Ishal, karin agrisi',  'Gastroenterit',   'Sivi destegi',           1);

INSERT INTO Tani (ZiyaretID, HastalikID, Aciklama) VALUES
(1, 2, N'Tonsiller hiperemik'), (3, 3, N'Stres ilişkili'), (4, 4, N'Hafif dehidratasyon');

INSERT INTO Receteler (ZiyaretID, PersonelID, ReceteTarihi) VALUES
(1, 1, CAST(DATEADD(DAY, -20, GETDATE()) AS DATE)),
(4, 1, CAST(DATEADD(DAY, -5,  GETDATE()) AS DATE));

INSERT INTO ReceteDetaylari (ReceteID, IlacID, KullanimSekli) VALUES
(1, 3, '2x1, 7 gun'), (1, 1, 'Gerekirse 3x1'), (2, 4, 'Gunde 3 olcek');

INSERT INTO IstenenTahliller (ZiyaretID, PersonelID, IstenenTarih, Aciklama) VALUES
(1, 1, CAST(DATEADD(DAY, -20, GETDATE()) AS DATE), 'Enfeksiyon takibi');

INSERT INTO IstenenTahlilDetaylari (TahlilID, TahlilTuruID, NumuneKodu, Sonuc, SonucTarihi) VALUES
(1, 1, 'N-0001', 'Lokosit hafif yuksek', CAST(DATEADD(DAY, -19, GETDATE()) AS DATE)),
(1, 2, 'N-0002', '12 mg/L',              CAST(DATEADD(DAY, -19, GETDATE()) AS DATE));

INSERT INTO TahlilSonuclari (TahlilDetayID, Sonuc, SonucTarihi) VALUES
(1, N'WBC 11.2 x10^9/L', CAST(DATEADD(DAY, -19, GETDATE()) AS DATE)),
(2, N'CRP 12 mg/L',      CAST(DATEADD(DAY, -19, GETDATE()) AS DATE));

INSERT INTO UygulananAsilar (OgrenciID, AsiID, UygulamaTarihi, SeriNo) VALUES
(2, 1, CAST(DATEADD(DAY, -15, GETDATE()) AS DATE), 'TD-2025-001');

INSERT INTO KullanilanSarfMalzeme (ZiyaretID, MalzemeID, KullanilanAdet) VALUES
(2, 1, 1), (2, 3, 2), (1, 4, 2);

INSERT INTO PersonelVardiya (PersonelID, BaslangicZamani, BitisZamani) VALUES
(1, '2026-01-05 08:00', '2026-01-05 16:00'),
(3, '2026-01-05 08:00', '2026-01-05 16:00'),
(2, '2026-01-05 16:00', '2026-01-06 00:00'),
(4, '2026-01-05 16:00', '2026-01-06 00:00');

INSERT INTO IzinliPersonel (PersonelID, IzinBaslangic, IzinBitis, Aciklama) VALUES
(2, '2026-02-02', '2026-02-06', N'Yıllık izin');

-- Appointments: two completed (linked to visits), three waiting for the admin panel demo
INSERT INTO Randevular (OgrenciID, PersonelID, RandevuTarihi, RandevuNedeni, RandevuDurumu, ZiyaretID) VALUES
(1, 1, DATEADD(MINUTE, 570, CAST(CAST(DATEADD(DAY, -20, GETDATE()) AS DATE) AS DATETIME)), 'Bogaz agrisi',        N'Gerçekleşti', 1),
(2, 3, DATEADD(MINUTE, 600, CAST(CAST(DATEADD(DAY, -15, GETDATE()) AS DATE) AS DATETIME)), N'Tetanoz aşısı',      N'Gerçekleşti', 2),
(5, 2, DATEADD(MINUTE, 540, CAST(CAST(DATEADD(DAY, 2, GETDATE()) AS DATE) AS DATETIME)), 'Kontrol muayenesi',   'Bekliyor',     NULL),
(6, 4, DATEADD(MINUTE, 630, CAST(CAST(DATEADD(DAY, 3, GETDATE()) AS DATE) AS DATETIME)), N'Grip aşısı',         'Bekliyor',     NULL),
(7, 1, DATEADD(MINUTE, 840, CAST(CAST(DATEADD(DAY, 4, GETDATE()) AS DATE) AS DATETIME)), 'Bel agrisi',          'Bekliyor',     NULL),
(8, 2, DATEADD(MINUTE, 660, CAST(CAST(DATEADD(DAY, -1, GETDATE()) AS DATE) AS DATETIME)), 'Alerji',              N'İptal',       NULL);
GO
