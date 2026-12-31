<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%@include file="/WEB-INF/cari.jspf"%>
<% String judul = "Transaksi dan penerimaan"; %>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (p == null) {
    String menunggu = "";
    String lain = "";
    for (Pesanan q : data.semuaPesanan()) {
        if (admin.bolehTerima(q)) {
            menunggu += barisPesanan(q, "Terima", "terima.jsp?kode=" + q.getId());
        } else if (q.getFinalPada() != null) {
            lain += barisPesanan(q, "Buka", "terima.jsp?kode=" + q.getId());
        }
    }
    if (menunggu.isEmpty()) {
        menunggu = kosong("Tidak ada sepatu yang ditunggu");
    }
    if (lain.isEmpty()) {
        lain = kosong("Belum ada transaksi");
    }
%>
  <h1>Transaksi dan penerimaan</h1>
  <%@include file="/WEB-INF/form-cari.jspf"%>
  <h2>Lunas, belum diterima</h2>
  <ul class="daftar"><%= menunggu %></ul>
  <h2>Transaksi lain</h2>
  <ul class="daftar"><%= lain %></ul>

<% } else {
    Pembayaran lunas = p.pembayaranLunas();
    ProsesLaundry proses = p.getProses();
    Pengguna pemilik = data.pengguna(p.getPelangganId());
    boolean tungguSerah = admin.bolehTerima(p) && proses == null;
    boolean tungguFoto = admin.bolehTerima(p) && proses != null;
    int nomor = 0; %>
  <a class="tautan" href="terima.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <% if (p.getStatus().equals(Pesanan.HANGUS)) { %>
    <p class="peringatan">Pesanan hangus. Pembayaran tetap LUNAS tanpa pengembalian dana.</p>
  <% } %>
  <dl>
    <dt>Pelanggan</dt><dd><%= aman(pemilik.getNama()) %>, <%= aman(pemilik.getWa()) %></dd>
    <dt>Status</dt><dd><%= status(p.getStatus()) %></dd>
    <dt>Jumlah</dt><dd><%= p.getDaftarDetail().size() %> pasang</dd>
    <% if (lunas == null) { %>
      <dt>Pembayaran</dt><dd>Belum lunas</dd>
    <% } else { %>
      <dt>Pembayaran</dt><dd>LUNAS, <%= waktu(lunas.getLunasPada()) %></dd>
      <dt>Batas serah</dt><dd><%= waktu(lunas.batasSerah()) %></dd>
    <% } %>
    <% if (proses != null) { %>
      <dt>Waktu serah</dt><dd><%= waktu(proses.getDiterima()) %></dd>
    <% } %>
  </dl>

  <% if (tungguSerah) { %>
    <form method="post" action="<%= php %>terima.php" data-tanya="Apakah semua <%= p.getDaftarDetail().size() %> pasang sudah lengkap? Penerimaan sebagian tidak dicatat.">
      <input type="hidden" name="aksi" value="serah">
      <input type="hidden" name="lengkap" value="1">
      <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
      <button class="tombol" type="submit">Catat Serah</button>
    </form>
  <% } %>

  <form method="post" action="<%= php %>terima.php" enctype="multipart/form-data" onsubmit="return periksaForm(this)" novalidate>
    <input type="hidden" name="aksi" value="konfirmasi">
    <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
    <% for (DetailPesanan d : p.getDaftarDetail()) {
        nomor++; %>
      <article class="pasang">
        <%= isiPasang(d, nomor) %>
        <div class="foto"><%= foto(d, DokumentasiFoto.PENGAJUAN) %><%= foto(d, DokumentasiFoto.BEFORE) %></div>
        <% if (tungguFoto) { %>
          <% if (!d.adaFoto(DokumentasiFoto.BEFORE)) { %>
            <%= kolomFoto("foto[" + d.getId() + "][]", "Unggah foto sebelum perawatan", "pratinjau") %>
          <% } %>
          <div class="kolom"><label>Kondisi aktual<textarea name="kondisi[<%= d.getId() %>]" rows="2" maxlength="1000"><%= aman(d.getKondisi()) %></textarea></label><p class="galat"></p></div>
        <% } %>
      </article>
    <% } %>
    <% if (tungguFoto) { %><button class="tombol" type="submit">Konfirmasi Penerimaan</button><% } %>
  </form>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
