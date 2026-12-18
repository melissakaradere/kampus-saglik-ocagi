# Kampüs Sağlık Ocağı — Campus Health Clinic Management System

A desktop application and relational database for a university health clinic. Students book appointments, clinic staff record visits, diagnoses, prescriptions, lab tests and vaccinations, and the clinic tracks vaccine and medical-supply stock.

Built for the Industrial Information Systems (Endüstriyel Bilgi Sistemleri) course at Eskişehir Technical University, Department of Industrial Engineering.

**Stack:** Java 21 (Swing) · Microsoft SQL Server · JDBC · JCalendar

> All data in this repository is synthetic. No real student, staff or patient information is included.

## What it does

| Screen | What happens |
|---|---|
| **Appointment form** (`RandevuForm`) | Look up a student by ID number or register a new one, pick a staff member, date and time. Checks for double-booking and enforces roles: only nurses give vaccinations, only doctors handle other visits. |
| **Admin panel** (`AdminPanel`) | Lists appointments, filters by student name, and marks an appointment as completed, which creates the visit record in one transaction. |
| **Vaccine stock** (`AsiStokPanel`) | Shows all vaccine lots and highlights those expiring within 3 months. |
| **Supply stock** (`StokPanel`, `MalzemeEkleDialog`) | Lists medical supplies and adds new ones. |

## Screenshots

All data shown is synthetic.

| Appointment form | Admin panel |
|---|---|
| ![Appointment form: student looked up by ID number, nurse selected for a vaccination](docs/img/02-appointment-form.png) | ![Admin panel listing appointments with status](docs/img/03-admin-panel.png) |
| **Supply stock** | **Vaccine lots expiring within 3 months** |
| ![Medical supply stock list](docs/img/04-supply-stock.png) | ![Vaccine stock filtered to lots expiring soon](docs/img/05-vaccine-expiring.png) |

## Database design

24 tables, 27 foreign keys, 11 check constraints and 12 unique constraints. The core of the model:

```mermaid
erDiagram
    Ogrenciler ||--o{ Randevular : books
    SaglikPersoneli ||--o{ Randevular : "is booked with"
    Randevular |o--o| Ziyaretler : "becomes"
    Ogrenciler ||--o{ Ziyaretler : visits
    SaglikPersoneli ||--o{ Ziyaretler : examines
    ZiyaretTurleri ||--o{ Ziyaretler : types
    Ziyaretler ||--o{ Tani : "diagnosed as"
    Hastaliklar ||--o{ Tani : "ICD-10"
    Ziyaretler ||--o{ Receteler : prescribes
    Receteler ||--o{ ReceteDetaylari : contains
    Ilaclar ||--o{ ReceteDetaylari : "drug"
    Ziyaretler ||--o{ IstenenTahliller : orders
    IstenenTahliller ||--o{ IstenenTahlilDetaylari : contains
    TahlilTurleri ||--o{ IstenenTahlilDetaylari : "test type"
    IstenenTahlilDetaylari ||--o{ TahlilSonuclari : results
    Ziyaretler ||--o{ KullanilanSarfMalzeme : uses
    SarfMalzemeStok ||--o{ KullanilanSarfMalzeme : "from stock"
    Ogrenciler ||--o{ UygulananAsilar : receives
    Asilar ||--o{ AsiStok : "lots"
    AsiStok ||--o{ UygulananAsilar : "serial no"
    PersonelTipleri ||--o{ SaglikPersoneli : types
    SaglikPersoneli ||--o{ PersonelVardiya : shifts
    SaglikPersoneli ||--o{ IzinliPersonel : leave
    Kullanici ||--o{ IslemLog : logs
```

The full diagram with every column is in [docs/er-diagram.md](docs/er-diagram.md).

Design choices worth noting:

- **Business rules live in the database as well as the UI.** Check constraints guard stock counts (`StokAdedi >= 0`), prices, quantities, date ranges (shift start < end, leave start ≤ end), 11-digit ID numbers and the allowed status values (`Bekliyor` / `Gerçekleşti` / `İptal`).
- **A visit is separate from an appointment.** An appointment (`Randevular`) is a booking; a visit (`Ziyaretler`) is what actually happened. Diagnoses, prescriptions, lab orders and used supplies all hang off the visit.
- **Vaccinations are traced to the lot.** `UygulananAsilar.SeriNo` references `AsiStok.SeriNo`, so every dose can be traced to a lot and its expiry date.
- **Lookup tables** for visit types, staff types, diseases (with ICD-10 codes), drugs (by barcode) and lab test types keep free text out of the transactional tables.

## Run it

1. **Database.** In SQL Server (Express is enough), run `db/schema.sql`, then `db/seed.sql`.
2. **Connection.** By default the app connects to `localhost:1433` with Windows authentication. To use something else, set an environment variable:
   ```
   KSO_DB_URL=jdbc:sqlserver://localhost:1433;databaseName=MedikoSosyal;user=sa;password=...;encrypt=false
   ```
3. **Start.**
   ```
   mvn compile exec:java
   ```
   Or import the folder into Eclipse or IntelliJ as a Maven project and run `ui.MainFrame`.

Demo admin login: `admin` / `1234`. Override it with `KSO_ADMIN_USER` and `KSO_ADMIN_PASSWORD`.

## Tests

`db/tests.sql` runs 15 checks against the database after `schema.sql` and `seed.sql`:

- **Appointment workflow:** completing an appointment creates and links the visit, an appointment cannot be completed twice, and linking to a visit that does not exist is rejected by the foreign key.
- **Double-booking:** the conflict query finds an occupied slot and frees an empty one.
- **Stock:** adding supplies, the expiring-vaccine query, and rejection of negative stock, zero-quantity usage and duplicate vaccine serial numbers.
- **Data rules:** short ID numbers, invalid statuses and reversed shift times are rejected; Turkish characters are stored correctly.

Everything runs in one transaction that is rolled back, so the database is unchanged afterwards. Open the file in SSMS and press F5; the last line should read `15 / 15 tests passed`.

![Test output in SSMS: 15 of 15 passed](docs/img/06-db-tests.png)

## Changes since the course submission

Cleaned up for publication:

- Fixed the supply form, which inserted into a table name (`Malzemeler`) that does not exist in the schema. It now writes to `SarfMalzemeStok`.
- Completing an appointment now creates the visit row and links it inside one transaction. Before, it set `ZiyaretID` to `MAX()+1` without creating the visit, which breaks the foreign key and can collide under concurrent use.
- The nurse/doctor role check reads the staff title from the database. Before, it used hard-coded staff IDs, and it now runs before a new student is saved.
- The connection string lives in one class (`db.Database`) and can be set from the environment. The admin login can be overridden the same way.
- Added a Maven build, a generated schema script, synthetic seed data, database tests, screenshots and the ER diagrams.

## Known limitations

- Admin login is a demo check, not real authentication. A next step would be to check the `Kullanici` table against salted password hashes (e.g. PBKDF2) and use its `Rol` column for role-based access to each screen.
- The `Kullanici.Sifre` column is designed for hashes, but the original project stored plain text; the seed data uses placeholders only.
- UI text is in Turkish.

## Project structure

```
src/
  db/Database.java          connection settings
  model/Ogrenci.java        student model
  ui/                       Swing screens (MainFrame is the entry point)
  DatabaseConnector.java    connection smoke test
db/
  schema.sql                24 tables with keys and constraints
  seed.sql                  synthetic demo data
  tests.sql                 15 database tests (rolled back after running)
docs/
  er-diagram.md             full ER diagram
  img/                      screenshots
pom.xml
```

## Authors

- **Melissa Bilge Karadere**
- **Doğa Akçay**

Industrial Information Systems (Endüstriyel Bilgi Sistemleri) course project, Department of Industrial Engineering, Eskişehir Technical University.
