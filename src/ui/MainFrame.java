package ui;

import java.awt.FlowLayout;
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.SwingUtilities;

public class MainFrame extends JFrame {

    private JButton ogrenciKayitBtn;
    private JButton randevuBtn;
    private JButton adminBtn;

    public MainFrame() {
        setTitle("Kampüs Sağlık Merkezi Ana Menü");
        setSize(400, 200);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new FlowLayout());

      ;
        randevuBtn = new JButton("Randevu Oluştur");
        adminBtn = new JButton("Admin Girişi");

     
        add(randevuBtn);
        add(adminBtn);

       
        randevuBtn.addActionListener(e -> {
            new RandevuForm().setVisible(true);
        });

        adminBtn.addActionListener(e -> {
            new AdminLoginForm().setVisible(true);
        });
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new MainFrame().setVisible(true));
    }
}

