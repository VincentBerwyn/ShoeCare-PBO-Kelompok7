<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%
    List<Pesanan> semua = (List<Pesanan>) request.getAttribute("semua");
    if (semua == null) {
        response.sendRedirect(ctx + "/DashboardServlet");
        return;
    }

    String pekerjaan = "";
    for (Pesanan p : semua) {
        if (admin.bolehVerifikasi(p)) {
            pekerjaan += barisPesanan(p, "Verifikasi", "admin/verifikasi.jsp?id=" + p.getId());
        } else if (admin.bolehTerima(p)) {
            pekerjaan += barisPesanan(p, "Terima", "admin/terima.jsp?kode=" + p.getKode());
        } else if (p.bolehMulai() || p.getStatus().equals(Pesanan.DIPROSES)) {
            pekerjaan += barisPesanan(p, "Kerjakan", "admin/proses.jsp?id=" + p.getId());
        } else if (admin.bolehSerahkan(p)) {
            pekerjaan += barisPesanan(p, "Serahkan", "admin/ambil.jsp?kode=" + p.getKode());
        }
    }
    if (pekerjaan.isEmpty()) {
        pekerjaan = kosong("Tidak ada pekerjaan");
    }
    String judul = "Dashboard";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <h1>Dashboard</h1>
  <div class="angka">
    <a href="admin/verifikasi.jsp"><span>Pengajuan</span><strong>${pengajuan}</strong></a>
    <a href="admin/terima.jsp"><span>Lunas, belum diterima</span><strong>${belumDiterima}</strong></a>
    <a href="admin/proses.jsp"><span>Antrean</span><strong>${antrean}</strong></a>
    <a href="admin/proses.jsp"><span>Diproses</span><strong>${diproses}</strong></a>
    <a href="admin/ambil.jsp"><span>Siap diambil</span><strong>${siapDiambil}</strong></a>
    <div><span>Pendapatan</span><strong>${pendapatan}</strong></div>
  </div>
  <h2>Perlu dikerjakan</h2>
  <ul class="daftar"><%= pekerjaan %></ul>
  <p><a href="admin/ambil.jsp">Pengambilan dan riwayat</a></p>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
