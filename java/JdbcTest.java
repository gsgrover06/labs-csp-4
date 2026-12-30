import java.sql.*;

public class JdbcTest {
    public static void main(String[] args) throws SQLException {
        String url = "jdbc:postgresql://localhost:5432/labdb";
        try (Connection con = DriverManager.getConnection(url, "student", "student");
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT version()")) {
            rs.next();
            System.out.println(rs.getString(1));
        }
    }
}
