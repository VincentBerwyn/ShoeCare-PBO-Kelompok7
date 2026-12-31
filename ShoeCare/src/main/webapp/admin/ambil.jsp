<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%@include file="/WEB-INF/cari.jspf"%>
<% String judul = "Pengambilan dan riwayat"; %>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (p == null) {
    String siap = "";
    String riwayat = "";
    for (Pesanan q : data.semuaPesanan()) {
        if (admin.bolehSerahkan(q)) {
            siap += barisPesanan(q, "Buka", "ambil.jsp?kode=" + q.getId());
        } else if (q.sudahBerakhir()) {
            riwayat += barisPesanan(q, "Buka Detail", "ambil.jsp?kode=" + q.getId());
        }
    }
    if (siap.isEmpty()) {
        siap = kosong("Belum ada yang siap diambil");
    }
    if (riwayat.isEmpty()) {
        riwayat = kosong("Belum ada riwayat");
    }
%>
  <h1>Pengambilan dan riwayat</h1>
  <%@include file="/WEB-INF/form-cari.jspf"%>
  <h2>Siap diambil</h2>
  <ul class="daftar"><%= siap %></ul>
  <h2>Riwayat</h2>
  <ul class="daftar"><%= riwayat %></ul>

<% } else {
    Pengguna pemilik = data.pengguna(p.getPelangganId());
    int nomor = 0; %>
  <a class="tautan" href="ambil.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <p><%= tandaStatus(p.getStatus()) %></p>
  <% if (!admin.bolehSerahkan(p) && !p.sudahBerakhir()) { %>
    <p class="peringatan">Belum siap diambil</p>
  <% } %>
  <div class="dua-sisi">
    <div>
      <% for (DetailPesanan d : p.getDaftarDetail()) {
          nomor++; %>
        <article class="pasang"><%= isiPasang(d, nomor) %><%= semuaFoto(d) %></article>
      <% } %>
    </div>
    <div>
      <h2>Serah kembali</h2>
      <dl>
        <dt>Pelanggan</dt><dd><%= aman(pemilik.getNama()) %>, <%= aman(pemilik.getWa()) %></dd>
        <dt>Jumlah</dt><dd><%= p.getDaftarDetail().size() %> pasang</dd>
        <% if (p.sudahLunas()) { %>
          <dt>Pembayaran</dt><dd>LUNAS, <%= p.pembayaranLunas().labelNominal() %></dd>
        <% } else { %>
          <dt>Pembayaran</dt><dd>Belum lunas</dd>
        <% } %>
      </dl>
      <% if (admin.bolehSerahkan(p)) { %>
        <form method="post" action="<%= php %>ambil.php" data-tanya="Serahkan semua sepatu untuk kode <%= p.getKode() %>?">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <button class="tombol" type="submit">Konfirmasi Pengambilan</button>
        </form>
      <% } %>
      <h2>Linimasa</h2>
      <%= linimasa(p) %>
    </div>
  </div>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
