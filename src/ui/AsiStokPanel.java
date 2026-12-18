package ui;

import db.Database;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.sql.*;

public class AsiStokPanel extends JFrame {

    private JTable asiTable;
    private DefaultTableModel tableModel;
    private JTextField searchField;

    public AsiStokPanel() {
        setTitle("Aşı Stok Paneli");
        setSize(900, 500);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout());

        // Arama alanı ve butonlar
        JPanel topPanel = new JPanel(new FlowLayout(FlowLayout.LEFT));
        topPanel.add(new JLabel("Aşı Ara:"));
        searchField = new JTextField(20);
        topPanel.add(searchField);
        JButton searchBtn = new JButton("Ara");
        JButton refreshBtn = new JButton("Yenile");
        topPanel.add(searchBtn);
        topPanel.add(refreshBtn);
        add(topPanel, BorderLayout.NORTH);
        JButton expiringSoonBtn = new JButton("3 Ay İçinde Son Kullanma");
        topPanel.add(expiringSoonBtn);
        expiringSoonBtn.addActionListener(e -> asiStoklariYaklasanSonKullanma());
     
      
        // Tablo modeli ve JTable
        tableModel = new DefaultTableModel(new String[]{"Aşı ID", "Seri No", "Stok Adedi", "Son Kullanma Tarihi"}, 0);
        asiTable = new JTable(tableModel);
        add(new JScrollPane(asiTable), BorderLayout.CENTER);

        // Buton işlevleri
        searchBtn.addActionListener(e -> asiStoklariYukle(searchField.getText().trim()));
        refreshBtn.addActionListener(e -> asiStoklariYukle(""));

        asiStoklariYukle("");
    }

    private Object asiStoklariYaklasanSonKullanma() {
        tableModel.setRowCount(0);
        String query = "SELECT AsiID, SeriNo, StokAdedi, SonKullanmaTarihi FROM AsiStok WHERE SonKullanmaTarihi <= DATEADD(MONTH, 3, GETDATE())";

        try (Connection conn = Database.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Object[] row = {
                    rs.getInt("AsiID"),
                    rs.getString("SeriNo"),
                    rs.getInt("StokAdedi"),
                    rs.getDate("SonKullanmaTarihi")
                };
                tableModel.addRow(row);
            }

        } catch (Exception e) {
            e.printStackTrace();
            JOptionPane.showMessageDialog(this, "Veriler yüklenemedi: " + e.getMessage());
        }



		return null;
	}

	private void asiStoklariYukle(String filter) {
        tableModel.setRowCount(0);
        String query = "SELECT AsiID, SeriNo, StokAdedi, SonKullanmaTarihi FROM AsiStok";
        if (!filter.isEmpty()) {
            query += " WHERE AsiID LIKE ?";
        }

        try (Connection conn = Database.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            if (!filter.isEmpty()) {
                stmt.setString(1, "%" + filter + "%");
            }

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Object[] row = {
                        rs.getInt("AsiID"),
     
                        rs.getString("SeriNo"),
                        rs.getInt("StokAdedi"),
                        rs.getDate("SonKullanmaTarihi")
                };
                tableModel.addRow(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
            JOptionPane.showMessageDialog(this, "Aşı stok verileri yüklenemedi: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new AsiStokPanel().setVisible(true));
    }
}

