<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<% String judul = "Progres dan riwayat"; %>

<% if (request.getParameter("id") == null) {
    String berjalan = "";
    String selesai = "";
    for (Pesanan q : data.pesananPelanggan(pelanggan.getId())) {
        String baris = barisPesanan(q, "Buka Detail", "riwayat.jsp?id=" + q.getId());
        if (q.sudahBerakhir()) {
            selesai += baris;
        } else {
            berjalan += baris;
        }
    }
    if (berjalan.isEmpty()) {
        berjalan = kosong("Tidak ada pesanan yang berjalan");
    }
    if (selesai.isEmpty()) {
        selesai = kosong("Belum ada riwayat");
    }
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <h1>Progres dan riwayat</h1>
  <h2>Sedang berjalan</h2>
  <ul class="daftar"><%= berjalan %></ul>
  <h2>Riwayat</h2>
  <ul class="daftar"><%= selesai %></ul>
  <p><a href="profil.jsp">Kembali ke beranda</a></p>
</main>

<% } else { %>
<%@include file="/WEB-INF/pesanan-saya.jspf"%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <a class="tautan" href="riwayat.jsp">Kembali ke riwayat</a>
  <h1><%= p.judul() %></h1>
  <p><%= tandaStatus(p.getStatus()) %></p>
  <div class="dua-sisi">
    <div>
      <h2>Linimasa</h2>
      <%= linimasa(p) %>
    </div>
    <div>
      <h2>Rincian</h2>
      <dl>
        <dt>Rencana serah</dt><dd><%= waktu(p.getTanggal()) %></dd>
        <% if (p.getProses() == null) { %>
          <dt>Diterima</dt><dd>Belum diserahkan</dd>
        <% } else { %>
          <dt>Diterima</dt><dd><%= waktu(p.getProses().getDiterima()) %></dd>
          <dt>Estimasi selesai</dt><dd><%= waktu(p.getProses().getEstimasi()) %></dd>
        <% } %>
        <dt>Total</dt><dd><%= rupiah(p.totalTampil()) %></dd>
      </dl>
      <% if (p.getProses() != null && p.getProses().getCatatan() != null) { %>
        <p>Catatan admin: <%= aman(p.getProses().getCatatan()) %></p><br>
      <% } %>
      <% if (p.sudahLunas()) { %>
        <a class="tombol garis" href="nota.jsp?id=<%= p.getId() %>">Lihat Nota</a>
      <% } %>
      <%@include file="/WEB-INF/tombol-batal.jspf"%>
    </div>
  </div>
  <h2>Foto dan layanan</h2>
  <% int nomor = 0;
     for (DetailPesanan d : p.getDaftarDetail()) {
         nomor++; %>
    <article class="pasang"><%= isiPasang(d, nomor) %><%= semuaFoto(d) %></article>
  <% } %>
</main>
<% } %>
<%@include file="/WEB-INF/bawah.jspf"%>
