package ui;

import javax.swing.*;
import java.awt.*;

public class AdminLoginForm extends JFrame {

    private JTextField usernameField;
    private JPasswordField passwordField;
    private JButton loginBtn;

    public AdminLoginForm() {
        setTitle("Admin Girişi");
        setSize(350, 200);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new GridBagLayout());

        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(10, 10, 10, 10);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        JLabel userLabel = new JLabel("Kullanıcı Adı:");
        gbc.gridx = 0;
        gbc.gridy = 0;
        add(userLabel, gbc);

        usernameField = new JTextField(15);
        gbc.gridx = 1;
        add(usernameField, gbc);

        JLabel passLabel = new JLabel("Şifre:");
        gbc.gridx = 0;
        gbc.gridy = 1;
        add(passLabel, gbc);

        passwordField = new JPasswordField(15);
        gbc.gridx = 1;
        add(passwordField, gbc);

        loginBtn = new JButton("Giriş Yap");
        gbc.gridx = 0;
        gbc.gridy = 2;
        gbc.gridwidth = 2;
        add(loginBtn, gbc);

        loginBtn.addActionListener(e -> girisYap());
    }

    private void girisYap() {
        String username = usernameField.getText().trim();
        String password = new String(passwordField.getPassword());

        // Demo login. Set KSO_ADMIN_USER / KSO_ADMIN_PASSWORD to override the demo defaults.
        String expectedUser = envOr("KSO_ADMIN_USER", "admin");
        String expectedPass = envOr("KSO_ADMIN_PASSWORD", "1234");
        if (username.equals(expectedUser) && password.equals(expectedPass)) {
            JOptionPane.showMessageDialog(this, "Giriş başarılı!");
            dispose(); // pencereyi kapat
            new AdminPanel().setVisible(true); // Admin panelini aç
        } else {
            JOptionPane.showMessageDialog(this, "Hatalı kullanıcı adı veya şifre.", "Hata", JOptionPane.ERROR_MESSAGE);
        }
    }

    private static String envOr(String key, String fallback) {
        String v = System.getenv(key);
        return (v == null || v.isBlank()) ? fallback : v;
    }
}

