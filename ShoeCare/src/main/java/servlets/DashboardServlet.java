package servlets;

import connection.PembacaData;
import connection.Tampilan;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.Admin;
import model.Pesanan;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!(request.getSession().getAttribute("akun") instanceof Admin)) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            List<Pesanan> semua = new PembacaData().semuaPesanan();

            long pendapatan = 0;
            for (Pesanan p : semua) {
                if (p.sudahLunas()) {
                    pendapatan += p.pembayaranLunas().getNominal();
                }
            }

            request.setAttribute("semua", semua);
            request.setAttribute("pengajuan", Tampilan.menurutStatus(semua, Pesanan.MENUNGGU_VERIFIKASI).size());
            request.setAttribute("belumDiterima", Tampilan.menurutStatus(semua, Pesanan.MENUNGGU_PENYERAHAN).size());
            request.setAttribute("antrean", Tampilan.menurutStatus(semua, Pesanan.DALAM_ANTREAN).size());
            request.setAttribute("diproses", Tampilan.menurutStatus(semua, Pesanan.DIPROSES).size());
            request.setAttribute("siapDiambil", Tampilan.menurutStatus(semua, Pesanan.SIAP_DIAMBIL).size());
            request.setAttribute("pendapatan", Tampilan.rupiah(pendapatan));
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("admin/dashboard.jsp").forward(request, response);
    }
}
