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
    String judul = "Verifikasi";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (p == null) {
    String daftar = "";
    for (Pesanan q : menurutStatus(data.semuaPesanan(), Pesanan.MENUNGGU_VERIFIKASI)) {
        daftar = barisPesanan(q, "Verifikasi", "verifikasi.jsp?id=" + q.getId()) + daftar;
    }
    if (daftar.isEmpty()) {
        daftar = kosong("Tidak ada reservasi baru");
    }
%>
  <h1>Verifikasi</h1>
  <p>Nilai semua pasang dalam satu pesanan, lalu kirim satu kali.</p>
  <ul class="daftar"><%= daftar %></ul>

<% } else if (!admin.bolehVerifikasi(p)) { %>
  <a class="tautan" href="verifikasi.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <p>Hasil sudah dikirim dan hanya bisa dibaca.</p>
  <% int nomor = 0;
     for (DetailPesanan d : p.getDaftarDetail()) {
         nomor++; %>
    <article class="pasang">
      <%= isiPasang(d, nomor) %>
      <div class="foto"><%= foto(d, DokumentasiFoto.PENGAJUAN) %></div>
      <p>Bahan <%= aman(d.getVerifikasi().getBahan()) %>. Hasil: <%= status(d.getVerifikasi().getHasil()) %>. <%= aman(d.getVerifikasi().getAlasan()) %></p>
    </article>
  <% } %>

<% } else {
    List<Layanan> katalog = data.layananAktif();
    int nomor = 0; %>
  <a class="tautan" href="verifikasi.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <p><%= p.getDaftarDetail().size() %> pasang, rencana serah <%= waktu(p.getTanggal()) %></p>

  <form method="post" action="<%= php %>verifikasi.php" onsubmit="return periksaForm(this)" novalidate>
    <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
    <% for (DetailPesanan d : p.getDaftarDetail()) {
        nomor++;
        int id = d.getId(); %>
      <article class="pasang">
        <%= isiPasang(d, nomor) %>
        <div class="foto"><%= foto(d, DokumentasiFoto.PENGAJUAN) %></div>

        <div class="kolom"><label>Perkiraan bahan *<input type="text" name="bahan[<%= id %>]" maxlength="80" required></label><p class="galat"></p></div>
        <div class="kolom"><p class="label">Hasil *</p>
          <label class="pilihan"><input type="radio" name="hasil[<%= id %>]" value="SESUAI" required onchange="bukaUsulan(this)"><span>Sesuai</span></label>
          <label class="pilihan"><input type="radio" name="hasil[<%= id %>]" value="SARAN" required onchange="bukaUsulan(this)"><span>Sarankan perubahan, pilihan awal masih layak</span></label>
          <label class="pilihan"><input type="radio" name="hasil[<%= id %>]" value="TIDAK_LAYAK" required onchange="bukaUsulan(this)"><span>Pilihan awal tidak layak</span></label>
          <p class="galat"></p></div>

        <div class="usulan" hidden>
          <div class="kolom"><label>Alasan *<textarea name="alasan[<%= id %>]" rows="2" maxlength="1000" required></textarea></label><p class="galat"></p></div>
          <div class="kolom"><p class="label">Usulan layanan utama *</p><%= pilihanLayanan(katalog, Layanan.UTAMA, "utama[" + id + "]", new ArrayList<>()) %><p class="galat"></p></div>
          <div class="kolom"><p class="label">Usulan tambahan</p><%= pilihanLayanan(katalog, Layanan.TAMBAHAN, "tambahan[" + id + "][]", d.getTambahan()) %><p class="galat"></p></div>
        </div>
      </article>
    <% } %>
    <button class="tombol" type="submit">Kirim Verifikasi</button>
  </form>
  <script>
    // Bagian usulan hanya terbuka jika hasilnya bukan SESUAI.
    function bukaUsulan(radio) {
      radio.closest(".pasang").querySelector(".usulan").hidden = radio.value === "SESUAI";
    }
  </script>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
