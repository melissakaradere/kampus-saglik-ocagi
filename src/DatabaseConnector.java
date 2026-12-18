import db.Database;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class DatabaseConnector {
    public static void main(String[] args) {
        String url = Database.url();

        try (Connection conn = Database.getConnection()) {
            System.out.println("✅ Bağlantı başarılı!");

            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT * FROM Ogrenciler"); // örnek tablo adı

            while (rs.next()) {
                System.out.println("Hasta Adı: " + rs.getString("ad")); // kendi kolon adına göre değiştir
            }

        } catch (SQLException e) {
            System.out.println("❌ Bağlantı hatası: " + e.getMessage());
            e.printStackTrace();
        }
    }
}










