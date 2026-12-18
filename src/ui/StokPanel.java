package ui;

import db.Database;
import java.awt.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;

public class StokPanel extends JFrame {
    private JTable stokTable;
    private DefaultTableModel tableModel;
    private JTextField searchField;

    public StokPanel() {
        setTitle("Sarf Malzeme Stok Paneli");
        setSize(1000, 500);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout());

        // Üst Panel
        JPanel topPanel = new JPanel(new FlowLayout(FlowLayout.LEFT));
        topPanel.add(new JLabel("Malzeme Ara:"));
        searchField = new JTextField(20);
        topPanel.add(searchField);

        JButton searchBtn = new JButton("Ara");
        JButton refreshBtn = new JButton("Yenile");
        JButton expiringBtn = new JButton("📅 Tarihi Yaklaşanlar");
        JButton addBtn = new JButton("➕ Malzeme Ekle");

        topPanel.add(searchBtn);
        topPanel.add(refreshBtn);
        topPanel.add(expiringBtn);
        topPanel.add(addBtn);
        add(topPanel, BorderLayout.NORTH);

        // Tablo
        tableModel = new DefaultTableModel(new String[]{
            "ID", "Malzeme Adı", "Fiyat", "Stok", "Son Kullanma Tarihi"
        }, 0);
        stokTable = new JTable(tableModel);
        add(new JScrollPane(stokTable), BorderLayout.CENTER);

        // Buton İşlevleri
        searchBtn.addActionListener(e -> stoklariYukle(searchField.getText().trim(), false));
        refreshBtn.addActionListener(e -> stoklariYukle("", false));
        expiringBtn.addActionListener(e -> stoklariYukle("", true));
        addBtn.addActionListener(e -> new MalzemeEkleDialog(this).setVisible(true));

        stoklariYukle("", false);
    }

    public void stoklariYukle(String filter, boolean sadeceTarihiYaklasanlar) {
        tableModel.setRowCount(0);
        String query = "SELECT MalzemeID, MalzemeAdi, BirimFiyat, StokAdedi, SonKullanmaTarihi FROM SarfMalzemeStok";
        boolean hasFilter = !filter.isEmpty();

        if (hasFilter) query += " WHERE MalzemeAdi LIKE ?";
        else if (sadeceTarihiYaklasanlar) query += " WHERE SonKullanmaTarihi <= ?";

        try (Connection conn = Database.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            if (hasFilter) {
                stmt.setString(1, "%" + filter + "%");
            } else if (sadeceTarihiYaklasanlar) {
                stmt.setDate(1, Date.valueOf(LocalDate.now().plusDays(30)));
            }

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Object[] row = {
                    rs.getInt("MalzemeID"),
                    rs.getString("MalzemeAdi"),
                    rs.getDouble("BirimFiyat"),
                    rs.getInt("StokAdedi"),
                    rs.getDate("SonKullanmaTarihi")
                };
                tableModel.addRow(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
            JOptionPane.showMessageDialog(this, "Malzeme verileri yüklenemedi: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new StokPanel().setVisible(true));
    }
}
