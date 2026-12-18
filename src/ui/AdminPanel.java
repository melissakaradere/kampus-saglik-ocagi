package ui;

import db.Database;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.sql.*;

public class AdminPanel extends JFrame {
    private JTable randevuTable;
    private DefaultTableModel tableModel;
    private JTextField adAraField;
    private JButton filtreleBtn, durumGuncelleBtn;
    
  


    public AdminPanel() {
        setTitle("Admin Paneli - Randevu Listesi");
        setSize(900, 600);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout());

        JPanel bottomPanel = new JPanel(new FlowLayout(FlowLayout.RIGHT));
        JButton sarfStokBtn = new JButton("Sarf Malzeme Stok Paneli");
        JButton asiStokBtn = new JButton("Aşı Stok Paneli");

        sarfStokBtn.addActionListener(e -> new StokPanel().setVisible(true));
        asiStokBtn.addActionListener(e -> new AsiStokPanel().setVisible(true));

        bottomPanel.add(sarfStokBtn);
        bottomPanel.add(asiStokBtn);

        add(bottomPanel, BorderLayout.SOUTH);

        tableModel = new DefaultTableModel(new String[]{
                "RandevuID", "ÖğrenciID", "Ad-Soyad", "Personel", "Tarih", "Saat", "Nedeni", "Durum"
        }, 0);
        randevuTable = new JTable(tableModel);
        add(new JScrollPane(randevuTable), BorderLayout.CENTER);

        JPanel controlPanel = new JPanel();
        adAraField = new JTextField(15);
        filtreleBtn = new JButton("Filtrele");
        durumGuncelleBtn = new JButton("✔️ Gerçekleşti Olarak İşaretle");

        controlPanel.add(new JLabel("Ad Ara:"));
        controlPanel.add(adAraField);
        controlPanel.add(filtreleBtn);
        controlPanel.add(durumGuncelleBtn);
       

        add(controlPanel, BorderLayout.NORTH);

        filtreleBtn.addActionListener(e -> randevulariYukle(adAraField.getText().trim()));
        durumGuncelleBtn.addActionListener(e -> guncelleDurum());

        randevulariYukle(null);
    }

    private void randevulariYukle(String adFiltre) {
        tableModel.setRowCount(0);
        String query = """
            SELECT r.RandevuID, o.OgrenciID, o.Ad + ' ' + o.Soyad AS OgrAdSoyad,
                   s.Ad + ' ' + s.Soyad AS PersonelAd, r.RandevuTarihi,
                   r.RandevuNedeni, r.RandevuDurumu
            FROM Randevular r
            JOIN Ogrenciler o ON r.OgrenciID = o.OgrenciID
            JOIN SaglikPersoneli s ON r.PersonelID = s.PersonelID
            """ + (adFiltre != null && !adFiltre.isEmpty() ? "WHERE o.Ad + ' ' + o.Soyad LIKE ?" : "") +
            " ORDER BY r.RandevuTarihi DESC";

        try (Connection conn = Database.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            if (adFiltre != null && !adFiltre.isEmpty()) {
                stmt.setString(1, "%" + adFiltre + "%");
            }

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Timestamp ts = rs.getTimestamp("RandevuTarihi");
                String tarih = new java.text.SimpleDateFormat("dd.MM.yyyy").format(ts);
                String saat = new java.text.SimpleDateFormat("HH:mm").format(ts);
                tableModel.addRow(new Object[]{
                        rs.getInt("RandevuID"),
                        rs.getInt("OgrenciID"),
                        rs.getString("OgrAdSoyad"),
                        rs.getString("PersonelAd"),
                        tarih,
                        saat,
                        rs.getString("RandevuNedeni"),
                        rs.getString("RandevuDurumu")
                });
            }

        } catch (Exception ex) {
            JOptionPane.showMessageDialog(this, "Veriler yüklenemedi:\n" + ex.getMessage(), "Hata", JOptionPane.ERROR_MESSAGE);
        }
    }

    private void guncelleDurum() {
        int selectedRow = randevuTable.getSelectedRow();
        if (selectedRow == -1) {
            JOptionPane.showMessageDialog(this, "Lütfen bir randevu seçin.");
            return;
        }

        int randevuID = (int) tableModel.getValueAt(selectedRow, 0);

        try (Connection conn = Database.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1) Create the visit (Ziyaretler) from the appointment, so Randevular.ZiyaretID
                //    points to a real row (FK) and the ID comes from IDENTITY, not MAX()+1.
                int yeniZiyaretID;
                try (PreparedStatement ins = conn.prepareStatement(
                        "INSERT INTO Ziyaretler (OgrenciID, PersonelID, ZiyaretTarihi, Sikayet) " +
                        "SELECT OgrenciID, PersonelID, RandevuTarihi, RandevuNedeni FROM Randevular " +
                        "WHERE RandevuID = ? AND RandevuDurumu = 'Bekliyor'",
                        Statement.RETURN_GENERATED_KEYS)) {
                    ins.setInt(1, randevuID);
                    if (ins.executeUpdate() == 0) {
                        conn.rollback();
                        JOptionPane.showMessageDialog(this, "Bu randevu zaten işlenmiş veya bulunamadı.");
                        return;
                    }
                    ResultSet keys = ins.getGeneratedKeys();
                    keys.next();
                    yeniZiyaretID = keys.getInt(1);
                }

                // 2) Mark the appointment as completed and link it to the visit.
                try (PreparedStatement upd = conn.prepareStatement(
                        "UPDATE Randevular SET RandevuDurumu = 'Gerçekleşti', ZiyaretID = ? WHERE RandevuID = ?")) {
                    upd.setInt(1, yeniZiyaretID);
                    upd.setInt(2, randevuID);
                    upd.executeUpdate();
                }

                conn.commit();
                JOptionPane.showMessageDialog(this, "Randevu güncellendi.\nYeni Ziyaret ID: " + yeniZiyaretID);
                randevulariYukle(adAraField.getText().trim());
            } catch (Exception inner) {
                conn.rollback();
                throw inner;
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            JOptionPane.showMessageDialog(this, "Güncelleme sırasında hata:\n" + ex.getMessage());
        }
    }

}

