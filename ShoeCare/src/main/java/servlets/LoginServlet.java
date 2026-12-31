package servlets;

import connection.PembacaData;
import connection.Tampilan;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.Admin;
import model.Pengguna;

// Sandi diperiksa oleh PHP (akun.php). Setelah benar, PHP membuka servlet ini
// supaya objek Pengguna disimpan di session Java.
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getParameter("logout") != null) {
            request.getSession().invalidate();
            if (request.getParameter("logout").equals("login")) {
                response.sendRedirect("login.jsp");
            } else {
                response.sendRedirect("KatalogServlet");
            }
            return;
        }

        Pengguna akun = null;
        try {
            akun = new PembacaData().penggunaDariKunci(Tampilan.cookie(request, "SCSESI"));
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        if (akun == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        request.getSession().setAttribute("akun", akun);

        // tuju adalah halaman yang tadi ingin dibuka sebelum login.
        String tuju = request.getParameter("tuju");
        if (akun instanceof Admin) {
            response.sendRedirect("DashboardServlet");
        } else if (tuju != null && tuju.matches("[a-z]+\\.jsp(\\?[A-Za-z0-9=&]*)?")) {
            response.sendRedirect(tuju);
        } else {
            response.sendRedirect("profil.jsp");
        }
    }
}
