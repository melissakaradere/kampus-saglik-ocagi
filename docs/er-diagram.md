# Entity-relationship diagram (full)

All 24 tables with their columns. Generated from the database model.

```mermaid
erDiagram
    Asilar {
        int AsiID PK
        varchar AsiAdi
    }
    AsiStok {
        int AsiStokID PK
        int AsiID FK
        varchar SeriNo
        date SonKullanmaTarihi
        int StokAdedi
    }
    Hastaliklar {
        int HastalikID PK
        nvarchar HastalikAdi
        nvarchar ICD10Kodu
    }
    Ilaclar {
        int IlacID PK
        varchar BarkodNo
        varchar IlacAdi
        varchar Formu
    }
    Kullanici {
        int KullaniciID PK
        nvarchar KullaniciAdi
        nvarchar Sifre
        nvarchar Rol
    }
    IslemLog {
        int LogID PK
        int KullaniciID FK
        datetime IslemTarihi
        nvarchar IslemAciklamasi
    }
    ZiyaretTurleri {
        int ZiyaretTuruID PK
        nvarchar ZiyaretTuruAdi
    }
    Ogrenciler {
        int OgrenciID PK
        char TCKimlikNo
        varchar Ad
        varchar Soyad
        date DogumTarihi
        char Cinsiyet
        varchar Telefon
        varchar Eposta
        varchar Bolum
    }
    PersonelTipleri {
        int PersonelTipiID PK
        nvarchar TipAdi
    }
    SaglikPersoneli {
        int PersonelID PK
        char TCKimlikNo
        varchar Ad
        varchar Soyad
        varchar Unvan
        varchar Telefon
        varchar Eposta
        int PersonelTipiID FK
    }
    Ziyaretler {
        int ZiyaretID PK
        int OgrenciID FK
        int PersonelID FK
        datetime ZiyaretTarihi
        varchar Sikayet
        varchar Teshis
        varchar Tedavi
        int ZiyaretTuruID FK
    }
    IstenenTahliller {
        int TahlilID PK
        int ZiyaretID FK
        int PersonelID FK
        date IstenenTarih
        text Aciklama
    }
    TahlilTurleri {
        int TahlilTuruID PK
        varchar TahlilKodu
        varchar TahlilAdi
    }
    IstenenTahlilDetaylari {
        int DetayID PK
        int TahlilID FK
        int TahlilTuruID FK
        varchar NumuneKodu
        varchar Sonuc
        date SonucTarihi
    }
    IzinliPersonel {
        int IzinID PK
        int PersonelID FK
        date IzinBaslangic
        date IzinBitis
        nvarchar Aciklama
    }
    SarfMalzemeStok {
        int MalzemeID PK
        varchar MalzemeAdi
        decimal BirimFiyat
        int StokAdedi
        date SonKullanmaTarihi
    }
    KullanilanSarfMalzeme {
        int KullanilanID PK
        int ZiyaretID FK
        int MalzemeID FK
        int KullanilanAdet
    }
    PersonelVardiya {
        int VardiyaID PK
        int PersonelID FK
        datetime BaslangicZamani
        datetime BitisZamani
    }
    Randevular {
        int RandevuID PK
        int OgrenciID FK
        int PersonelID FK
        datetime RandevuTarihi
        varchar RandevuNedeni
        varchar RandevuDurumu
        int ZiyaretID FK
    }
    Receteler {
        int ReceteID PK
        int ZiyaretID FK
        int PersonelID FK
        date ReceteTarihi
    }
    ReceteDetaylari {
        int ReceteDetayID PK
        int ReceteID FK
        int IlacID FK
        varchar KullanimSekli
    }
    TahlilSonuclari {
        int SonucID PK
        int TahlilDetayID FK
        nvarchar Sonuc
        date SonucTarihi
    }
    Tani {
        int TaniID PK
        int ZiyaretID FK
        int HastalikID FK
        nvarchar Aciklama
    }
    UygulananAsilar {
        int UygulamaID PK
        int OgrenciID FK
        int AsiID FK
        date UygulamaTarihi
        varchar SeriNo FK
    }
    Asilar ||--o{ AsiStok : "AsiID"
    Kullanici ||--o{ IslemLog : "KullaniciID"
    PersonelTipleri ||--o{ SaglikPersoneli : "PersonelTipiID"
    ZiyaretTurleri ||--o{ Ziyaretler : "ZiyaretTuruID"
    Ogrenciler ||--o{ Ziyaretler : "OgrenciID"
    SaglikPersoneli ||--o{ Ziyaretler : "PersonelID"
    Ziyaretler ||--o{ IstenenTahliller : "ZiyaretID"
    SaglikPersoneli ||--o{ IstenenTahliller : "PersonelID"
    IstenenTahliller ||--o{ IstenenTahlilDetaylari : "TahlilID"
    TahlilTurleri ||--o{ IstenenTahlilDetaylari : "TahlilTuruID"
    SaglikPersoneli ||--o{ IzinliPersonel : "PersonelID"
    Ziyaretler ||--o{ KullanilanSarfMalzeme : "ZiyaretID"
    SarfMalzemeStok ||--o{ KullanilanSarfMalzeme : "MalzemeID"
    SaglikPersoneli ||--o{ PersonelVardiya : "PersonelID"
    Ziyaretler ||--o{ Randevular : "ZiyaretID"
    Ogrenciler ||--o{ Randevular : "OgrenciID"
    SaglikPersoneli ||--o{ Randevular : "PersonelID"
    Ziyaretler ||--o{ Receteler : "ZiyaretID"
    SaglikPersoneli ||--o{ Receteler : "PersonelID"
    Receteler ||--o{ ReceteDetaylari : "ReceteID"
    Ilaclar ||--o{ ReceteDetaylari : "IlacID"
    IstenenTahlilDetaylari ||--o{ TahlilSonuclari : "TahlilDetayID"
    Ziyaretler ||--o{ Tani : "ZiyaretID"
    Hastaliklar ||--o{ Tani : "HastalikID"
    AsiStok ||--o{ UygulananAsilar : "SeriNo"
    Ogrenciler ||--o{ UygulananAsilar : "OgrenciID"
    Asilar ||--o{ UygulananAsilar : "AsiID"
```

