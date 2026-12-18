package ui;

import db.Database;
import javax.swing.*;
import java.awt.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Date;

public class MalzemeEkleDialog extends JDialog {
    private JTextField adField, fiyatField, stokField;
    private JSpinner tarihSpinner;
    private JButton kaydetBtn;

    public MalzemeEkleDialog(JFrame parent) {
        super(parent, "Yeni Malzeme Ekle", true);
        setSize(400, 300);
        setLocationRelativeTo(parent);
        setLayout(new GridBagLayout());
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(10, 10, 10, 10);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        adField = new JTextField();
        fiyatField = new JTextField();
        stokField = new JTextField();
        tarihSpinner = new JSpinner(new SpinnerDateModel(new Date(), null, null, java.util.Calendar.DAY_OF_MONTH));
        JSpinner.DateEditor dateEditor = new JSpinner.DateEditor(tarihSpinner, "yyyy-MM-dd");
        tarihSpinner.setEditor(dateEditor);

        kaydetBtn = new JButton("Kaydet");
        kaydetBtn.addActionListener(e -> malzemeKaydet());

        String[] labels = {"Malzeme Adı:", "Birim Fiyat:", "Stok Adedi:", "Son Kullanma Tarihi:"};
        Component[] fields = {adField, fiyatField, stokField, tarihSpinner};

        for (int i = 0; i < labels.length; i++) {
            gbc.gridx = 0; gbc.gridy = i;
            add(new JLabel(labels[i]), gbc);
            gbc.gridx = 1;
            add(fields[i], gbc);
        }

        gbc.gridx = 0; gbc.gridy = labels.length; gbc.gridwidth = 2;
        add(kaydetBtn, gbc);
    }

    private void malzemeKaydet() {
        String ad = adField.getText().trim();
        String fiyatStr = fiyatField.getText().trim();
        String stokStr = stokField.getText().trim();
        Date tarih = (Date) tarihSpinner.getValue();

        if (ad.isEmpty() || fiyatStr.isEmpty() || stokStr.isEmpty()) {
            JOptionPane.showMessageDialog(this, "Lütfen tüm alanları doldurun.");
            return;
        }

        try {
            double fiyat = Double.parseDouble(fiyatStr);
            int stok = Integer.parseInt(stokStr);
            String formattedDate = new SimpleDateFormat("yyyy-MM-dd").format(tarih);

            try (Connection conn = Database.getConnection()) {
                String sql = "INSERT INTO SarfMalzemeStok (MalzemeAdi, BirimFiyat, StokAdedi, SonKullanmaTarihi) VALUES (?, ?, ?, ?)";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, ad);
                stmt.setDouble(2, fiyat);
                stmt.setInt(3, stok);
                stmt.setString(4, formattedDate);
                stmt.executeUpdate();
                JOptionPane.showMessageDialog(this, "Malzeme başarıyla eklendi.");
                dispose();
            }
        } catch (NumberFormatException nfe) {
            JOptionPane.showMessageDialog(this, "Lütfen fiyat ve stok alanlarını doğru formatta girin.");
        } catch (Exception ex) {
            ex.printStackTrace();
            JOptionPane.showMessageDialog(this, "Hata: " + ex.getMessage());
        }
    }
}

