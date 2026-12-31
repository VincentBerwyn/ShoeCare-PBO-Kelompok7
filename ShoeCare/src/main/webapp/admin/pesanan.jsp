<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%
    Pesanan p = null;
    try {
        if (request.getParameter("id") != null) {
            p = data.pesanan(angka(request.getParameter("id")));
        }
    } catch (PesananTidakDitemukanException ex) {
        p = null;
    }
    String judul = "Kelola pesanan";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (p == null) {
    String dipilih = "";
    if (request.getParameter("status") != null) {
        dipilih = request.getParameter("status");
    }

    List<Pesanan> daftar = data.semuaPesanan();
    if (!dipilih.isEmpty()) {
        daftar = menurutStatus(daftar, dipilih);
    }

    String[] semuaStatus = {
        Pesanan.MENUNGGU_VERIFIKASI, Pesanan.MENUNGGU_PERSETUJUAN, Pesanan.MENUNGGU_PEMBAYARAN,
        Pesanan.MENUNGGU_PENYERAHAN, Pesanan.DALAM_ANTREAN, Pesanan.DIPROSES, Pesanan.SIAP_DIAMBIL,
        Pesanan.SELESAI, Pesanan.DIBATALKAN, Pesanan.KEDALUWARSA, Pesanan.HANGUS
    };
%>
  <h1>Kelola pesanan</h1>
  <p>Semua pesanan pelanggan. Pesanan yang belum dibayar bisa dibatalkan dari halaman detailnya.</p>

  <form class="cari" method="get">
    <div class="kolom">
      <label>Tampilkan status
        <select name="status" onchange="this.form.submit()">
          <option value="">Semua pesanan</option>
          <% for (String s : semuaStatus) { %>
            <option value="<%= s %>" <%= s.equals(dipilih) ? "selected" : "" %>><%= status(s) %></option>
          <% } %>
        </select>
      </label>
    </div>
  </form>

  <ul class="daftar">
    <% for (Pesanan q : daftar) { %>
      <%= barisPesanan(q, "Kelola", "pesanan.jsp?id=" + q.getId()) %>
    <% } %>
    <% if (daftar.isEmpty()) { %><%= kosong("Tidak ada pesanan") %><% } %>
  </ul>

<% } else {
    Pengguna pemilik = data.pengguna(p.getPelangganId());
    int nomor = 0;

    String halaman = "";
    String tombol = "";
    if (admin.bolehVerifikasi(p)) {
        halaman = "verifikasi.jsp?id=" + p.getId();
        tombol = "Verifikasi Foto";
    } else if (admin.bolehTerima(p)) {
        halaman = "terima.jsp?kode=" + p.getId();
        tombol = "Terima Sepatu";
    } else if (p.bolehMulai() || p.getStatus().equals(Pesanan.DIPROSES)) {
        halaman = "proses.jsp?id=" + p.getId();
        tombol = "Kerjakan";
    } else if (admin.bolehSerahkan(p)) {
        halaman = "ambil.jsp?kode=" + p.getId();
        tombol = "Serahkan Sepatu";
    }
%>
  <a class="tautan" href="pesanan.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <p><%= tandaStatus(p.getStatus()) %></p>
  <% if (p.getStatus().equals(Pesanan.MENUNGGU_PERSETUJUAN)) { %>
    <p class="peringatan">Pelanggan belum menanggapi usulan layanan. Kalau pelanggan tidak setuju, pesanan ini bisa dibatalkan.</p>
  <% } %>

  <div class="dua-sisi">
    <div>
      <% for (DetailPesanan d : p.getDaftarDetail()) {
          nomor++; %>
        <article class="pasang">
          <%= isiPasang(d, nomor) %>
          <%= semuaFoto(d) %>
          <% if (d.getVerifikasi() != null) { %>
            <p>Hasil verifikasi: <%= status(d.getVerifikasi().getHasil()) %>. Bahan <%= aman(d.getVerifikasi().getBahan()) %>.</p>
            <% if (d.getVerifikasi().getAlasan() != null) { %>
              <p>Alasan usulan: <%= aman(d.getVerifikasi().getAlasan()) %></p>
            <% } %>
          <% } %>
        </article>
      <% } %>
    </div>
    <div>
      <h2>Rincian</h2>
      <dl>
        <dt>Pelanggan</dt><dd><%= aman(pemilik.getNama()) %></dd>
        <dt>WhatsApp</dt><dd><%= aman(pemilik.getWa()) %></dd>
        <dt>Dipesan</dt><dd><%= waktu(p.getDibuat()) %></dd>
        <dt>Rencana serah</dt><dd><%= waktu(p.getTanggal()) %></dd>
        <dt>Total</dt><dd><%= rupiah(p.totalTampil()) %></dd>
      </dl>
      <div class="deret">
        <% if (!tombol.isEmpty()) { %><a class="tombol" href="<%= halaman %>"><%= tombol %></a><% } %>
        <%@include file="/WEB-INF/tombol-batal.jspf"%>
      </div>
      <h2>Linimasa</h2>
      <%= linimasa(p) %>
    </div>
  </div>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
