<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%
    String daftar = "";
    for (Pesanan p : data.pesananPelanggan(pelanggan.getId())) {
        String halaman = "riwayat.jsp";
        String tombol = "Buka Detail";
        if (pelanggan.bolehMenanggapi(p)) {
            halaman = "tanggapan.jsp";
            tombol = "Tanggapi Usulan";
        } else if (pelanggan.bolehBayar(p)) {
            halaman = "bayar.jsp";
            tombol = "Bayar";
        } else if (p.sudahLunas()) {
            halaman = "nota.jsp";
            tombol = "Lihat Nota";
        }
        halaman += "?id=" + p.getId();

        if (p.getId() == angka(request.getParameter("id"))) {
            response.sendRedirect(halaman);
            return;
        }
        daftar += barisPesanan(p, tombol, halaman);
    }

    if (request.getParameter("id") != null) {
        titipPesan(response, "Pesanan tidak ditemukan");
        response.sendRedirect("profil.jsp");
        return;
    }
    if (daftar.isEmpty()) {
        daftar = kosong("Belum ada pesanan");
    }
    String judul = "Pesanan Saya";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <div class="kepala-halaman">
    <h1>Pesanan Saya</h1>
    <a class="tombol" href="reservasi.jsp">Buat Reservasi</a>
  </div>
  <ul class="daftar"><%= daftar %></ul>
  <p><a href="riwayat.jsp">Lihat progres dan riwayat</a></p>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
