package servlets;

import connection.PembacaData;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.Layanan;

@WebServlet("/KatalogServlet")
public class KatalogServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            PembacaData data = new PembacaData();
            request.setAttribute("daftarLayanan", data.layananAktif());

            if (request.getParameter("id") != null) {
                for (Layanan l : data.layananAktif()) {
                    if (request.getParameter("id").equals("" + l.getId())) {
                        request.setAttribute("layanan", l);
                    }
                }
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }
}
