<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%@include file="/WEB-INF/pesanan-saya.jspf"%>
<%
    Pembayaran lunas = p.pembayaranLunas();
    ProsesLaundry proses = p.getProses();
    String judul = "Nota digital";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main class="sedang">
<% if (lunas == null) { %>
  <h1>Nota belum tersedia</h1>
  <p>Nota terbit setelah pembayaran berhasil.</p>
  <br><a class="tombol" href="pesanan.jsp">Pesanan Saya</a>
<% } else { %>
  <article class="nota">
    <div class="baris"><h1>Nota digital</h1><strong class="lunas">LUNAS</strong></div>
    <p class="kode"><%= p.getKode() %></p>
    <p>Tunjukkan kode ini saat menyerahkan dan mengambil sepatu.</p>

    <% if (p.getStatus().equals(Pesanan.HANGUS)) { %>
      <p class="peringatan">Pesanan hangus karena sepatu tidak diserahkan sampai batas waktu. Hak layanan berakhir dan dana tidak dikembalikan.</p>
    <% } %>
    <% if (p.getStatus().equals(Pesanan.SIAP_DIAMBIL)) { %>
      <p>Sepatu siap diambil.</p>
    <% } %>

    <% int nomor = 0;
       for (DetailPesanan d : p.getDaftarDetail()) {
           nomor++; %>
      <article class="pasang"><%= isiPasang(d, nomor) %></article>
    <% } %>

    <div class="total"><span>Total</span><strong><%= lunas.labelNominal() %></strong></div>
    <dl>
      <dt>Status</dt><dd><%= status(p.getStatus()) %></dd>
      <dt>Nama</dt><dd><%= aman(pelanggan.getNama()) %></dd>
      <dt>Nomor transaksi</dt><dd><%= lunas.getId() %></dd>
      <dt>Waktu lunas</dt><dd><%= waktu(lunas.getLunasPada()) %></dd>
      <dt>Rencana serah</dt><dd><%= waktu(p.getTanggal()) %></dd>
      <dt>Batas serah</dt><dd><%= waktu(lunas.batasSerah()) %></dd>
      <% if (proses == null) { %>
        <dt>Diterima</dt><dd>Belum diserahkan</dd>
      <% } else { %>
        <dt>Diterima</dt><dd><%= waktu(proses.getDiterima()) %></dd>
        <dt>Estimasi selesai</dt><dd><%= waktu(proses.getEstimasi()) %></dd>
      <% } %>
      <dt>Lokasi</dt><dd><%= Pengaturan.ALAMAT %></dd>
      <dt>Jam buka</dt><dd><%= jamBuka() %> setiap hari</dd>
    </dl>
    <div class="deret jangan-cetak">
      <a class="tombol" href="riwayat.jsp?id=<%= p.getId() %>">Lihat Progres</a>
      <button class="tombol garis" type="button" onclick="window.print()">Cetak</button>
    </div>
  </article>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
