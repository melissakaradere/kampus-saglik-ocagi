-- Kampüs Sağlık Ocağı (MedikoSosyal) — SQL Server schema
-- Generated from the project's .bacpac model. No data included.

IF DB_ID('MedikoSosyal') IS NULL CREATE DATABASE MedikoSosyal COLLATE Turkish_CI_AS;
GO
USE MedikoSosyal;
GO

CREATE TABLE [dbo].[Asilar] (
    [AsiID] INT IDENTITY(1,1) NOT NULL,
    [AsiAdi] VARCHAR(100) NOT NULL,
    CONSTRAINT [PK_Asilar] PRIMARY KEY ([AsiID]),
    CONSTRAINT [UQ_Asilar_AsiAdi] UNIQUE ([AsiAdi])
);
GO

CREATE TABLE [dbo].[AsiStok] (
    [AsiStokID] INT IDENTITY(1,1) NOT NULL,
    [AsiID] INT NOT NULL,
    [SeriNo] VARCHAR(50) NOT NULL,
    [SonKullanmaTarihi] DATE NOT NULL,
    [StokAdedi] INT NULL,
    CONSTRAINT [PK_AsiStok] PRIMARY KEY ([AsiStokID]),
    CONSTRAINT [UQ_AsiStok_SeriNo] UNIQUE ([SeriNo]),
    CONSTRAINT [CK_AsiStok_1] CHECK ([StokAdedi]>=(0)),
    CONSTRAINT [FK_AsiStok_AsiID] FOREIGN KEY ([AsiID]) REFERENCES [dbo].[Asilar] ([AsiID])
);
GO

CREATE TABLE [dbo].[Hastaliklar] (
    [HastalikID] INT IDENTITY(1,1) NOT NULL,
    [HastalikAdi] NVARCHAR(100) NOT NULL,
    [ICD10Kodu] NVARCHAR(10) NOT NULL,
    CONSTRAINT [PK_Hastaliklar] PRIMARY KEY ([HastalikID]),
    CONSTRAINT [UQ_Hastaliklar_ICD10Kodu] UNIQUE ([ICD10Kodu]),
    CONSTRAINT [UQ_Hastaliklar_HastalikAdi] UNIQUE ([HastalikAdi])
);
GO

CREATE TABLE [dbo].[Ilaclar] (
    [IlacID] INT IDENTITY(1,1) NOT NULL,
    [BarkodNo] VARCHAR(50) NOT NULL,
    [IlacAdi] VARCHAR(100) NOT NULL,
    [Formu] VARCHAR(50) NULL,
    CONSTRAINT [PK_Ilaclar] PRIMARY KEY ([IlacID]),
    CONSTRAINT [UQ_Ilaclar_BarkodNo] UNIQUE ([BarkodNo])
);
GO

CREATE TABLE [dbo].[Kullanici] (
    [KullaniciID] INT IDENTITY(1,1) NOT NULL,
    [KullaniciAdi] NVARCHAR(50) NOT NULL,
    [Sifre] NVARCHAR(255) NOT NULL,
    [Rol] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Kullanici] PRIMARY KEY ([KullaniciID]),
    CONSTRAINT [UQ_Kullanici_KullaniciAdi] UNIQUE ([KullaniciAdi]),
    CONSTRAINT [CK_Kullanici_1] CHECK ([Rol]='Yönetici' OR [Rol]='Personel' OR [Rol]='Admin')
);
GO

CREATE TABLE [dbo].[IslemLog] (
    [LogID] INT IDENTITY(1,1) NOT NULL,
    [KullaniciID] INT NULL,
    [IslemTarihi] DATETIME NULL DEFAULT (getdate()),
    [IslemAciklamasi] NVARCHAR(255) NULL,
    CONSTRAINT [PK_IslemLog] PRIMARY KEY ([LogID]),
    CONSTRAINT [FK_IslemLog_KullaniciID] FOREIGN KEY ([KullaniciID]) REFERENCES [dbo].[Kullanici] ([KullaniciID])
);
GO

CREATE TABLE [dbo].[ZiyaretTurleri] (
    [ZiyaretTuruID] INT IDENTITY(1,1) NOT NULL,
    [ZiyaretTuruAdi] NVARCHAR(100) NOT NULL,
    CONSTRAINT [PK_ZiyaretTurleri] PRIMARY KEY ([ZiyaretTuruID]),
    CONSTRAINT [UQ_ZiyaretTurleri_ZiyaretTuruAdi] UNIQUE ([ZiyaretTuruAdi])
);
GO

CREATE TABLE [dbo].[Ogrenciler] (
    [OgrenciID] INT IDENTITY(1,1) NOT NULL,
    [TCKimlikNo] CHAR(11) NOT NULL,
    [Ad] VARCHAR(50) NOT NULL,
    [Soyad] VARCHAR(50) NOT NULL,
    [DogumTarihi] DATE NOT NULL,
    [Cinsiyet] CHAR(1) NULL,
    [Telefon] VARCHAR(15) NULL,
    [Eposta] VARCHAR(100) NULL,
    [Bolum] VARCHAR(100) NULL,
    CONSTRAINT [PK_Ogrenciler] PRIMARY KEY ([OgrenciID]),
    CONSTRAINT [UQ_Ogrenciler_TCKimlikNo] UNIQUE ([TCKimlikNo]),
    CONSTRAINT [CK_Ogrenciler_1] CHECK (len([TCKimlikNo])=(11)),
    CONSTRAINT [CK_Ogrenciler_2] CHECK ([Cinsiyet]='K' OR [Cinsiyet]='E')
);
GO

CREATE TABLE [dbo].[PersonelTipleri] (
    [PersonelTipiID] INT IDENTITY(1,1) NOT NULL,
    [TipAdi] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_PersonelTipleri] PRIMARY KEY ([PersonelTipiID]),
    CONSTRAINT [UQ_PersonelTipleri_TipAdi] UNIQUE ([TipAdi])
);
GO

CREATE TABLE [dbo].[SaglikPersoneli] (
    [PersonelID] INT IDENTITY(1,1) NOT NULL,
    [TCKimlikNo] CHAR(11) NOT NULL,
    [Ad] VARCHAR(50) NOT NULL,
    [Soyad] VARCHAR(50) NOT NULL,
    [Unvan] VARCHAR(50) NOT NULL,
    [Telefon] VARCHAR(15) NULL,
    [Eposta] VARCHAR(100) NULL,
    [PersonelTipiID] INT NULL,
    CONSTRAINT [PK_SaglikPersoneli] PRIMARY KEY ([PersonelID]),
    CONSTRAINT [UQ_SaglikPersoneli_TCKimlikNo] UNIQUE ([TCKimlikNo]),
    CONSTRAINT [CK_SaglikPersoneli_1] CHECK (len([TCKimlikNo])=(11)),
    CONSTRAINT [FK_SaglikPersoneli_PersonelTipiID] FOREIGN KEY ([PersonelTipiID]) REFERENCES [dbo].[PersonelTipleri] ([PersonelTipiID])
);
GO

CREATE TABLE [dbo].[Ziyaretler] (
    [ZiyaretID] INT IDENTITY(1,1) NOT NULL,
    [OgrenciID] INT NOT NULL,
    [PersonelID] INT NOT NULL,
    [ZiyaretTarihi] DATETIME NOT NULL,
    [Sikayet] VARCHAR(255) NULL,
    [Teshis] VARCHAR(255) NULL,
    [Tedavi] VARCHAR(255) NULL,
    [ZiyaretTuruID] INT NULL,
    CONSTRAINT [PK_Ziyaretler] PRIMARY KEY ([ZiyaretID]),
    CONSTRAINT [FK_Ziyaretler_ZiyaretTuruID] FOREIGN KEY ([ZiyaretTuruID]) REFERENCES [dbo].[ZiyaretTurleri] ([ZiyaretTuruID]),
    CONSTRAINT [FK_Ziyaretler_OgrenciID] FOREIGN KEY ([OgrenciID]) REFERENCES [dbo].[Ogrenciler] ([OgrenciID]),
    CONSTRAINT [FK_Ziyaretler_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[IstenenTahliller] (
    [TahlilID] INT IDENTITY(1,1) NOT NULL,
    [ZiyaretID] INT NOT NULL,
    [PersonelID] INT NOT NULL,
    [IstenenTarih] DATE NOT NULL,
    [Aciklama] TEXT NULL,
    CONSTRAINT [PK_IstenenTahliller] PRIMARY KEY ([TahlilID]),
    CONSTRAINT [FK_IstenenTahliller_ZiyaretID] FOREIGN KEY ([ZiyaretID]) REFERENCES [dbo].[Ziyaretler] ([ZiyaretID]),
    CONSTRAINT [FK_IstenenTahliller_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[TahlilTurleri] (
    [TahlilTuruID] INT IDENTITY(1,1) NOT NULL,
    [TahlilKodu] VARCHAR(20) NOT NULL,
    [TahlilAdi] VARCHAR(100) NOT NULL,
    CONSTRAINT [PK_TahlilTurleri] PRIMARY KEY ([TahlilTuruID]),
    CONSTRAINT [UQ_TahlilTurleri_TahlilKodu] UNIQUE ([TahlilKodu])
);
GO

CREATE TABLE [dbo].[IstenenTahlilDetaylari] (
    [DetayID] INT IDENTITY(1,1) NOT NULL,
    [TahlilID] INT NOT NULL,
    [TahlilTuruID] INT NOT NULL,
    [NumuneKodu] VARCHAR(50) NULL,
    [Sonuc] VARCHAR(255) NULL,
    [SonucTarihi] DATE NULL,
    CONSTRAINT [PK_IstenenTahlilDetaylari] PRIMARY KEY ([DetayID]),
    CONSTRAINT [FK_IstenenTahlilDetaylari_TahlilID] FOREIGN KEY ([TahlilID]) REFERENCES [dbo].[IstenenTahliller] ([TahlilID]),
    CONSTRAINT [FK_IstenenTahlilDetaylari_TahlilTuruID] FOREIGN KEY ([TahlilTuruID]) REFERENCES [dbo].[TahlilTurleri] ([TahlilTuruID])
);
GO

CREATE TABLE [dbo].[IzinliPersonel] (
    [IzinID] INT IDENTITY(1,1) NOT NULL,
    [PersonelID] INT NOT NULL,
    [IzinBaslangic] DATE NOT NULL,
    [IzinBitis] DATE NOT NULL,
    [Aciklama] NVARCHAR(255) NULL,
    CONSTRAINT [PK_IzinliPersonel] PRIMARY KEY ([IzinID]),
    CONSTRAINT [CK_IzinliPersonel_1] CHECK ([IzinBaslangic]<=[IzinBitis]),
    CONSTRAINT [FK_IzinliPersonel_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[SarfMalzemeStok] (
    [MalzemeID] INT IDENTITY(1,1) NOT NULL,
    [MalzemeAdi] VARCHAR(100) NOT NULL,
    [BirimFiyat] DECIMAL(10,2) NULL,
    [StokAdedi] INT NULL,
    [SonKullanmaTarihi] DATE NULL,
    CONSTRAINT [PK_SarfMalzemeStok] PRIMARY KEY ([MalzemeID]),
    CONSTRAINT [UQ_SarfMalzemeStok_MalzemeAdi] UNIQUE ([MalzemeAdi]),
    CONSTRAINT [CK_SarfMalzemeStok_1] CHECK ([BirimFiyat]>=(0)),
    CONSTRAINT [CK_SarfMalzemeStok_2] CHECK ([StokAdedi]>=(0))
);
GO

CREATE TABLE [dbo].[KullanilanSarfMalzeme] (
    [KullanilanID] INT IDENTITY(1,1) NOT NULL,
    [ZiyaretID] INT NOT NULL,
    [MalzemeID] INT NOT NULL,
    [KullanilanAdet] INT NULL,
    CONSTRAINT [PK_KullanilanSarfMalzeme] PRIMARY KEY ([KullanilanID]),
    CONSTRAINT [CK_KullanilanSarfMalzeme_1] CHECK ([KullanilanAdet]>(0)),
    CONSTRAINT [FK_KullanilanSarfMalzeme_ZiyaretID] FOREIGN KEY ([ZiyaretID]) REFERENCES [dbo].[Ziyaretler] ([ZiyaretID]),
    CONSTRAINT [FK_KullanilanSarfMalzeme_MalzemeID] FOREIGN KEY ([MalzemeID]) REFERENCES [dbo].[SarfMalzemeStok] ([MalzemeID])
);
GO

CREATE TABLE [dbo].[PersonelVardiya] (
    [VardiyaID] INT IDENTITY(1,1) NOT NULL,
    [PersonelID] INT NOT NULL,
    [BaslangicZamani] DATETIME NOT NULL,
    [BitisZamani] DATETIME NOT NULL,
    CONSTRAINT [PK_PersonelVardiya] PRIMARY KEY ([VardiyaID]),
    CONSTRAINT [CK_PersonelVardiya_1] CHECK ([BaslangicZamani]<[BitisZamani]),
    CONSTRAINT [FK_PersonelVardiya_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[Randevular] (
    [RandevuID] INT IDENTITY(1,1) NOT NULL,
    [OgrenciID] INT NOT NULL,
    [PersonelID] INT NOT NULL,
    [RandevuTarihi] DATETIME NOT NULL,
    [RandevuNedeni] VARCHAR(255) NULL,
    [RandevuDurumu] VARCHAR(20) NULL,
    [ZiyaretID] INT NULL,
    CONSTRAINT [PK_Randevular] PRIMARY KEY ([RandevuID]),
    CONSTRAINT [CK_Randevular_1] CHECK ([RandevuDurumu]='İptal' OR [RandevuDurumu]='Gerçekleşti' OR [RandevuDurumu]='Bekliyor'),
    CONSTRAINT [FK_Randevular_ZiyaretID] FOREIGN KEY ([ZiyaretID]) REFERENCES [dbo].[Ziyaretler] ([ZiyaretID]),
    CONSTRAINT [FK_Randevular_OgrenciID] FOREIGN KEY ([OgrenciID]) REFERENCES [dbo].[Ogrenciler] ([OgrenciID]),
    CONSTRAINT [FK_Randevular_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[Receteler] (
    [ReceteID] INT IDENTITY(1,1) NOT NULL,
    [ZiyaretID] INT NOT NULL,
    [PersonelID] INT NOT NULL,
    [ReceteTarihi] DATE NOT NULL,
    CONSTRAINT [PK_Receteler] PRIMARY KEY ([ReceteID]),
    CONSTRAINT [FK_Receteler_ZiyaretID] FOREIGN KEY ([ZiyaretID]) REFERENCES [dbo].[Ziyaretler] ([ZiyaretID]),
    CONSTRAINT [FK_Receteler_PersonelID] FOREIGN KEY ([PersonelID]) REFERENCES [dbo].[SaglikPersoneli] ([PersonelID])
);
GO

CREATE TABLE [dbo].[ReceteDetaylari] (
    [ReceteDetayID] INT IDENTITY(1,1) NOT NULL,
    [ReceteID] INT NOT NULL,
    [IlacID] INT NOT NULL,
    [KullanimSekli] VARCHAR(255) NULL,
    CONSTRAINT [PK_ReceteDetaylari] PRIMARY KEY ([ReceteDetayID]),
    CONSTRAINT [FK_ReceteDetaylari_ReceteID] FOREIGN KEY ([ReceteID]) REFERENCES [dbo].[Receteler] ([ReceteID]),
    CONSTRAINT [FK_ReceteDetaylari_IlacID] FOREIGN KEY ([IlacID]) REFERENCES [dbo].[Ilaclar] ([IlacID])
);
GO

CREATE TABLE [dbo].[TahlilSonuclari] (
    [SonucID] INT IDENTITY(1,1) NOT NULL,
    [TahlilDetayID] INT NOT NULL,
    [Sonuc] NVARCHAR(250) NULL,
    [SonucTarihi] DATE NOT NULL,
    CONSTRAINT [PK_TahlilSonuclari] PRIMARY KEY ([SonucID]),
    CONSTRAINT [FK_TahlilSonuclari_TahlilDetayID] FOREIGN KEY ([TahlilDetayID]) REFERENCES [dbo].[IstenenTahlilDetaylari] ([DetayID])
);
GO

CREATE TABLE [dbo].[Tani] (
    [TaniID] INT IDENTITY(1,1) NOT NULL,
    [ZiyaretID] INT NOT NULL,
    [HastalikID] INT NOT NULL,
    [Aciklama] NVARCHAR(250) NULL,
    CONSTRAINT [PK_Tani] PRIMARY KEY ([TaniID]),
    CONSTRAINT [FK_Tani_ZiyaretID] FOREIGN KEY ([ZiyaretID]) REFERENCES [dbo].[Ziyaretler] ([ZiyaretID]),
    CONSTRAINT [FK_Tani_HastalikID] FOREIGN KEY ([HastalikID]) REFERENCES [dbo].[Hastaliklar] ([HastalikID])
);
GO

CREATE TABLE [dbo].[UygulananAsilar] (
    [UygulamaID] INT IDENTITY(1,1) NOT NULL,
    [OgrenciID] INT NOT NULL,
    [AsiID] INT NOT NULL,
    [UygulamaTarihi] DATE NOT NULL,
    [SeriNo] VARCHAR(50) NULL,
    CONSTRAINT [PK_UygulananAsilar] PRIMARY KEY ([UygulamaID]),
    CONSTRAINT [FK_UygulananAsilar_SeriNo] FOREIGN KEY ([SeriNo]) REFERENCES [dbo].[AsiStok] ([SeriNo]),
    CONSTRAINT [FK_UygulananAsilar_OgrenciID] FOREIGN KEY ([OgrenciID]) REFERENCES [dbo].[Ogrenciler] ([OgrenciID]),
    CONSTRAINT [FK_UygulananAsilar_AsiID] FOREIGN KEY ([AsiID]) REFERENCES [dbo].[Asilar] ([AsiID])
);
GO
