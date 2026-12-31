package connection;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class JDBC {
    private Connection con;

    public void connect() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Driver MySQL tidak ditemukan");
        }
        con = DriverManager.getConnection(Pengaturan.DB_URL, Pengaturan.DB_USER, Pengaturan.DB_SANDI);
    }

    public void disconnect() {
        try {
            if (con != null) {
                con.close();
            }
        } catch (SQLException e) {
            System.out.println("Gagal menutup koneksi: " + e.getMessage());
        }
    }

    public ResultSet getData(String query) throws SQLException {
        return con.prepareStatement(query).executeQuery();
    }

    // Tanda tanya (?) diisi terpisah supaya aman dari SQL injection.
    public ResultSet getData(String query, Object nilai) throws SQLException {
        PreparedStatement ps = con.prepareStatement(query);
        ps.setObject(1, nilai);
        return ps.executeQuery();
    }
}
