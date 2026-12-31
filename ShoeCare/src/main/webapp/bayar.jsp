<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%@include file="/WEB-INF/pesanan-saya.jspf"%>
<%
    boolean habis = p.getStatus().equals(Pesanan.KEDALUWARSA);
    if (!habis && !pelanggan.bolehBayar(p)) {
        response.sendRedirect("pesanan.jsp?id=" + p.getId());
        return;
    }
    LocalDateTime kini = Pengaturan.kini();
    Pembayaran aktif = percobaanAktif(p);
    List<LocalDate> tanggal = Pengaturan.pilihanTanggal();
    String judul = "Pembayaran";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <h1>Pembayaran</h1>

<% if (habis) { %>
  <p>Tagihan ini sudah lewat 24 jam, jadi tidak bisa dibayar lagi. Kamu bisa membuat reservasi baru.</p>
  <br><a class="tombol" href="riwayat.jsp">Lihat Riwayat</a>

<% } else { %>
  <section class="dua-sisi">
    <div>
      <p class="lembut"><%= p.judul() %></p>
      <p class="nominal"><%= rupiah(p.totalTampil()) %></p>

      <% if (!Pengaturan.tanggalTersedia(p.getTanggal(), kini)) { %>
        <form method="post" action="<%= php %>bayar.php" onsubmit="return periksaForm(this)" novalidate>
          <input type="hidden" name="aksi" value="tanggal">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <p>Tanggal penyerahanmu sudah lewat. Pilih tanggal baru dulu sebelum membayar, ya. Harga dan layananmu tidak berubah.</p>
          <div class="kolom">
            <label>Tanggal penyerahan *<input type="date" name="tanggal" required min="<%= tanggal.get(0) %>" max="<%= tanggal.get(tanggal.size() - 1) %>"></label>
            <p class="galat"></p>
          </div>
          <button class="tombol" type="submit">Simpan Tanggal</button>
        </form>

      <% } else if (aktif != null) { %>
        <img class="logo-qr" src="assets/images/logo-qris.webp" alt="QRIS">
        <p class="lembut">Simulasi untuk tugas kuliah. Jangan pindai dengan aplikasi bank atau dompet digital.</p>
        <a id="tautan-qr" href="transaksi.jsp?t=<%= aktif.getToken() %>">
          <img class="qr" src="<%= php %>qr.php?t=<%= aktif.getToken() %>" width="240" height="240" alt="QR transaksi <%= aktif.getId() %>">
        </a>
        <p>Transaksi <%= aktif.getId() %>. Sisa waktu QR <strong id="sisa" data-detik="<%= Duration.between(kini, aktif.getBerakhir()).getSeconds() %>"></strong></p>
        <p class="lembut">Pindai tangkapan layar QR di komputer ini, atau klik gambarnya, untuk membuka halaman transaksi. Tidak ada uang yang berpindah.</p>
        <script>hitungMundur("sisa");</script>

      <% } else if (p.getPembayaran().isEmpty()) { %>
        <form method="post" action="<%= php %>bayar.php" id="form-qr">
          <input type="hidden" name="aksi" value="qr">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <button class="tombol" type="submit">Tampilkan QR</button>
        </form>
        <% if (!pesan.startsWith("gagal|")) { %>
          <script>elemen("form-qr").submit();</script>
        <% } %>

      <% } else { %>
        <form method="post" action="<%= php %>bayar.php">
          <input type="hidden" name="aksi" value="qr">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <p>Pembayaran sebelumnya gagal, dibatalkan, atau waktunya habis. Tagihan masih berlaku, buat QR baru untuk melanjutkan.</p><br>
          <button class="tombol" type="submit">Coba Lagi</button>
        </form>
      <% } %>
    </div>

    <div>
      <h2>Rincian</h2>
      <% int nomor = 0;
         for (DetailPesanan d : p.getDaftarDetail()) {
             nomor++; %>
        <article class="pasang"><%= isiPasang(d, nomor) %></article>
      <% } %>
      <dl>
        <dt>Rencana serah</dt><dd><%= waktu(p.getTanggal()) %></dd>
        <dt>Bayar sebelum</dt><dd><%= waktu(p.batasBayar()) %></dd>
      </dl>
      <p class="lembut">QR berlaku 15 menit dan tagihan 24 jam. Setelah lunas, serahkan semua sepatumu dalam 24 jam pada jam buka. Kalau lewat, pesanan hangus dan dana tidak dikembalikan.</p>
      <br>
      <%@include file="/WEB-INF/tombol-batal.jspf"%>
    </div>
  </section>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
