<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%
    Pesanan p = null;
    Pembayaran aktif = null;
    try {
        p = data.pesananDariToken("" + request.getParameter("t"));
        if (pelanggan.bolehBayar(p)) {
            aktif = percobaanAktif(p);
        }
    } catch (PesananTidakDitemukanException ex) {
        p = null;
    }

    if (p != null && pelanggan.milikSaya(p) && p.sudahLunas()) {
        response.sendRedirect("nota.jsp?id=" + p.getId());
        return;
    }

    if (aktif != null && !aktif.getToken().equals(request.getParameter("t"))) {
        aktif = null;
    }
    String judul = "Transaksi pembayaran";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main class="sempit">
<% if (aktif != null) { %>
  <h1>Transaksi pembayaran</h1>
  <p class="nominal"><%= aktif.labelNominal() %></p>
  <dl>
    <dt>Nama usaha</dt><dd>ShoeCare</dd>
    <dt>Nomor transaksi</dt><dd><%= aktif.getId() %></dd>
    <dt>Sisa waktu</dt><dd id="sisa" data-detik="<%= Duration.between(Pengaturan.kini(), aktif.getBerakhir()).getSeconds() %>"></dd>
  </dl>
  <div class="deret">
    <form method="post" action="<%= php %>bayar.php">
      <input type="hidden" name="aksi" value="bayar">
      <input type="hidden" name="token" value="<%= aktif.getToken() %>">
      <button class="tombol" type="submit">Bayar Sekarang</button>
    </form>
    <form method="post" action="<%= php %>bayar.php">
      <input type="hidden" name="aksi" value="batal">
      <input type="hidden" name="token" value="<%= aktif.getToken() %>">
      <button class="tombol garis" type="submit">Batalkan Pembayaran</button>
    </form>
  </div>
  <script>hitungMundur("sisa");</script>
<% } else { %>
  <h1>Transaksi tidak aktif</h1>
  <p>QR sudah dipakai atau waktunya habis. Buka lagi halaman pembayaran untuk membuat QR baru.</p>
  <br><a class="tombol" href="pesanan.jsp">Pesanan Saya</a>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
