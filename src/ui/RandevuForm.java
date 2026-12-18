package ui;

import db.Database;
import javax.swing.*;
import java.awt.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import com.toedter.calendar.JDateChooser;

public class RandevuForm extends JFrame {
   
	private static final long serialVersionUID = 1L;
	private JTextField tcField, adField, soyadField, telField, emailField, bolumField, nedenField;
    private JDateChooser dateChooser, dogumTarihiChooser;
    private JComboBox<String> saatBox, personelBox, cinsiyetBox;
    private JButton tcSorgulaBtn, kaydetBtn;
    private JPanel formPanel;
    private JLabel ogrenciIdLabel;
    private int ogrenciId = -1;

    public RandevuForm() {
        setTitle("Randevu Oluştur");
        setSize(600, 620);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout());

        JPanel tcPanel = new JPanel(new FlowLayout());
        JLabel tcLabel = new JLabel("TC Kimlik No:");
        tcField = new JTextField(15);
        tcSorgulaBtn = new JButton("Sorgula");
        tcPanel.add(tcLabel);
        tcPanel.add(tcField);
        tcPanel.add(tcSorgulaBtn);
        add(tcPanel, BorderLayout.NORTH);

        formPanel = new JPanel(new GridBagLayout());
        formPanel.setVisible(false);
        add(formPanel, BorderLayout.CENTER);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(8, 8, 8, 8);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        adField = new JTextField();
        soyadField = new JTextField();
        telField = new JTextField();
        emailField = new JTextField();
        bolumField = new JTextField();
        dogumTarihiChooser = new JDateChooser();
        dogumTarihiChooser.setDateFormatString("dd.MM.yyyy");

        cinsiyetBox = new JComboBox<>(new String[]{"E", "K"});
        ogrenciIdLabel = new JLabel("-");
        dateChooser = new JDateChooser();
        dateChooser.setDateFormatString("dd.MM.yyyy");
        dateChooser.setMinSelectableDate(new Date());

        saatBox = new JComboBox<>();
        for (int h = 9; h <= 17; h++) {
            saatBox.addItem(String.format("%02d:00:00", h));
            if (h != 17) saatBox.addItem(String.format("%02d:30:00", h));
        }

        nedenField = new JTextField();
        personelBox = new JComboBox<>();

        String[] labels = {
            "Ad:", "Soyad:", "Telefon:", "E-Posta:", "Bölüm:", "Doğum Tarihi:",
            "Cinsiyet:", "Öğrenci ID:", "Tarih (Randevu):", "Saat (30dk):", 
            "Randevu Nedeni:", "Personel Seçimi:"
        };

        Component[] fields = {
            adField, soyadField, telField, emailField, bolumField, dogumTarihiChooser,
            cinsiyetBox, ogrenciIdLabel, dateChooser, saatBox, nedenField, personelBox
        };

        for (int i = 0; i < labels.length; i++) {
            gbc.gridx = 0; gbc.gridy = i;
            formPanel.add(new JLabel(labels[i]), gbc);
            gbc.gridx = 1;
            formPanel.add(fields[i], gbc);
        }

        kaydetBtn = new JButton("Kaydet");
        gbc.gridx = 0; gbc.gridy++; gbc.gridwidth = 2;
        formPanel.add(kaydetBtn, gbc);

        loadPersonelList();
        tcSorgulaBtn.addActionListener(e -> sorgulaTc());
        kaydetBtn.addActionListener(e -> kaydetRandevu());
    }
    private void loadPersonelList() {
        try (Connection conn = Database.getConnection()) {
            String sql = "SELECT PersonelID, Ad, Soyad, Unvan FROM SaglikPersoneli";
            PreparedStatement stmt = conn.prepareStatement(sql);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                int id = rs.getInt("PersonelID");
                String unvan = rs.getString("Unvan");
                String adSoyad = rs.getString("Ad") + " " + rs.getString("Soyad");
                personelBox.addItem(id + " - " + unvan + " " + adSoyad);
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            JOptionPane.showMessageDialog(this, "Personel listesi yüklenemedi.");
        }
    }

    private void sorgulaTc() {
        String tc = tcField.getText().trim();
        if (tc.isEmpty()) {
            JOptionPane.showMessageDialog(this, "Lütfen TC girin.");
            return;
        }
        try (Connection conn = Database.getConnection()) {
            String sql = "SELECT * FROM Ogrenciler WHERE TcKimlikNo = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, tc);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                ogrenciId = rs.getInt("OgrenciID");
                adField.setText(rs.getString("Ad"));
                soyadField.setText(rs.getString("Soyad"));
                telField.setText(rs.getString("Telefon"));
                emailField.setText(rs.getString("Eposta"));
                bolumField.setText(rs.getString("Bolum"));
                cinsiyetBox.setSelectedItem(rs.getString("Cinsiyet"));
                dogumTarihiChooser.setDate(rs.getDate("DogumTarihi"));
                ogrenciIdLabel.setText(String.valueOf(ogrenciId));
                adField.setEditable(false); soyadField.setEditable(false); telField.setEditable(false);
                emailField.setEditable(false); bolumField.setEditable(false); cinsiyetBox.setEnabled(false); dogumTarihiChooser.setEnabled(false);
            } else {
                ogrenciId = -1;
                adField.setText(""); soyadField.setText(""); telField.setText(""); emailField.setText(""); bolumField.setText("");
                cinsiyetBox.setSelectedIndex(0); dogumTarihiChooser.setDate(null); ogrenciIdLabel.setText("Yeni kayıt");
                adField.setEditable(true); soyadField.setEditable(true); telField.setEditable(true);
                emailField.setEditable(true); bolumField.setEditable(true); cinsiyetBox.setEnabled(true); dogumTarihiChooser.setEnabled(true);
            }
            formPanel.setVisible(true);
            this.revalidate();
        } catch (Exception ex) {
            ex.printStackTrace();
            JOptionPane.showMessageDialog(this, "Sorgulama sırasında hata oluştu.");
        }
    }

    private void kaydetRandevu() {
        try (Connection conn = Database.getConnection()) {
            String tc = tcField.getText().trim();
            String ad = adField.getText().trim();
            String soyad = soyadField.getText().trim();
            String tel = telField.getText().trim();
            String email = emailField.getText().trim();
            String bolum = bolumField.getText().trim();
            String cinsiyet = (String) cinsiyetBox.getSelectedItem();
            Date dogumTarihi = dogumTarihiChooser.getDate();
            String neden = nedenField.getText().trim();
            String saat = (String) saatBox.getSelectedItem();
            String tarih = new SimpleDateFormat("dd.MM.yyyy").format(dateChooser.getDate());
            int personelId = Integer.parseInt(((String) personelBox.getSelectedItem()).split(" - ")[0]);

            // Zorunlu alan kontrolü
            if (tc.isEmpty() || ad.isEmpty() || soyad.isEmpty() || tel.isEmpty() || email.isEmpty()
                    || bolum.isEmpty() || cinsiyet.equals("Seçiniz") || dogumTarihi == null
                    || neden.isEmpty() || tarih.isEmpty() || saat == null) {
                JOptionPane.showMessageDialog(this, "Lütfen tüm alanları doldurun.");
                return;
            }

            // Randevu çakışma kontrolü
            PreparedStatement kontrol = conn.prepareStatement(
                "SELECT COUNT(*) FROM Randevular WHERE PersonelID=? AND FORMAT(RandevuTarihi,'dd.MM.yyyy HH:mm:ss')=?");
            kontrol.setInt(1, personelId);
            kontrol.setString(2, tarih + " " + saat);
            ResultSet rsKontrol = kontrol.executeQuery();
            if (rsKontrol.next() && rsKontrol.getInt(1) > 0) {
                JOptionPane.showMessageDialog(this, "Bu saat için seçilen personelde zaten bir randevu var.");
                return;
            }

            // Görev kontrolü: aşıyı sadece hemşire, diğer işlemleri sadece doktor yapar.
            // Unvan veritabanından okunur (önceden personel ID'leri 3 ve 4 sabit yazılıydı).
            boolean isAsi = neden.toLowerCase().contains("aşı");
            boolean isHemsire = false;
            try (PreparedStatement unvanStmt = conn.prepareStatement(
                    "SELECT Unvan FROM SaglikPersoneli WHERE PersonelID = ?")) {
                unvanStmt.setInt(1, personelId);
                ResultSet rsUnvan = unvanStmt.executeQuery();
                if (rsUnvan.next()) {
                    isHemsire = rsUnvan.getString(1).toLowerCase().contains("hemşire");
                }
            }
            if (isAsi && !isHemsire) {
                JOptionPane.showMessageDialog(this, "Aşı işlemleri sadece hemşire tarafından yapılabilir.");
                return;
            } else if (!isAsi && isHemsire) {
                JOptionPane.showMessageDialog(this, "Bu işlem için sadece doktor seçebilirsiniz.");
                return;
            }

            // Yeni öğrenci ekle
            if (ogrenciId == -1) {
                PreparedStatement insertOgr = conn.prepareStatement(
                    "INSERT INTO Ogrenciler (Ad, Soyad, TcKimlikNo, Telefon, Eposta, Bolum, Cinsiyet, DogumTarihi) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
                insertOgr.setString(1, ad);
                insertOgr.setString(2, soyad);
                insertOgr.setString(3, tc);
                insertOgr.setString(4, tel);
                insertOgr.setString(5, email);
                insertOgr.setString(6, bolum);
                insertOgr.setString(7, cinsiyet);
                insertOgr.setDate(8, new java.sql.Date(dogumTarihi.getTime()));
                insertOgr.executeUpdate();
                ResultSet keys = insertOgr.getGeneratedKeys();
                if (keys.next()) {
                    ogrenciId = keys.getInt(1);
                    ogrenciIdLabel.setText(String.valueOf(ogrenciId));
                }
            }

            // Randevu kaydı
            PreparedStatement insertRandevu = conn.prepareStatement(
                "INSERT INTO Randevular (OgrenciID, PersonelID, RandevuTarihi, RandevuNedeni, RandevuDurumu) " +
                "VALUES (?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
            insertRandevu.setInt(1, ogrenciId);
            insertRandevu.setInt(2, personelId);
         // 1. Tarihi al
            Date selectedDate = dateChooser.getDate();

            // 2. Saat bilgisini al
            String[] timeParts = saat.split(":");
            int hour = Integer.parseInt(timeParts[0]);
            int minute = Integer.parseInt(timeParts[1]);

            // 3. Calendar ile birleştir
            Calendar cal = Calendar.getInstance();
            cal.setTime(selectedDate);
            cal.set(Calendar.HOUR_OF_DAY, hour);
            cal.set(Calendar.MINUTE, minute);
            cal.set(Calendar.SECOND, 0);

            // 4. Timestamp olarak gönder
            insertRandevu.setTimestamp(3, new Timestamp(cal.getTimeInMillis()));

            insertRandevu.setString(4, neden);
            insertRandevu.setString(5, "Bekliyor");

            int result = insertRandevu.executeUpdate();
            if (result > 0) {
                ResultSet rs = insertRandevu.getGeneratedKeys();
                if (rs.next()) {
                    int randevuId = rs.getInt(1);
                    JOptionPane.showMessageDialog(this, "✅ Randevunuz başarıyla oluşturuldu!\nRandevu Numaranız: " + randevuId);
                }
            }
        }
            catch (Exception ex) {
            ex.printStackTrace();
            JOptionPane.showMessageDialog(this, "❌ Hata: " + ex.getMessage());
        }
    }
        public static void main(String[] args) {
            SwingUtilities.invokeLater(() -> new RandevuForm().setVisible(true));
        }
    }




