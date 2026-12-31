<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%@include file="/WEB-INF/pesanan-saya.jspf"%>
<%
    if (!pelanggan.bolehMenanggapi(p)) {
        response.sendRedirect("pesanan.jsp?id=" + p.getId());
        return;
    }
    List<DetailPesanan> daftarUsulan = data.usulan(p.getId());
    int nomor = 0;
    String judul = "Tanggapan layanan";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main class="sedang">
  <h1>Tanggapan layanan</h1>
  <p><%= p.judul() %>. Setelah melihat fotomu, kami menyarankan layanan lain. Pilih yang ingin kamu pakai untuk tiap pasang.</p>

  <form method="post" action="<%= php %>pilih.php" onsubmit="return konfirmasi(this)" onchange="hitungTotal()" id="form-tanggapan" novalidate>
    <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">

    <% for (DetailPesanan d : p.getDaftarDetail()) {
        nomor++;
        Verifikasi v = d.getVerifikasi();

        DetailPesanan u = null;
        for (DetailPesanan calon : daftarUsulan) {
            if (calon.getId() == d.getId()) {
                u = calon;
            }
        }
        String tanda = "+";
        if (u != null && u.subtotal() < d.subtotal()) {
            tanda = "";
        }
    %>
      <article class="pasang">
        <%= isiPasang(d, nomor) %>
        <div class="foto"><%= foto(d, DokumentasiFoto.PENGAJUAN) %></div>

        <% if (u == null) { %>
          <p class="lembut" data-tetap="<%= d.subtotal() %>">Pilihanmu sudah sesuai. Tidak ada yang perlu diubah.</p>
        <% } else { %>
          <p><strong>Bahan:</strong> <%= aman(v.getBahan()) %></p>
          <p><strong>Alasan:</strong> <%= aman(v.getAlasan()) %></p>
          <table class="banding">
            <tr><th></th><th>Awal</th><th>Usulan</th></tr>
            <tr><td>Layanan</td><td><%= aman(namaLayanan(d)) %></td><td><%= aman(namaLayanan(u)) %></td></tr>
            <tr><td>Harga</td><td><%= rupiah(d.subtotal()) %></td><td><%= rupiah(u.subtotal()) %></td></tr>
            <tr><td>Durasi</td><td><%= d.durasi() %> hari</td><td><%= u.durasi() %> hari</td></tr>
            <tr><td>Selisih</td><td></td><td><%= tanda %><%= rupiah(v.selisih(d.subtotal(), u.subtotal())) %></td></tr>
          </table>
          <div class="kolom">
            <label class="pilihan"><input type="radio" name="pilihan[<%= d.getId() %>]" value="USULAN" data-harga="<%= u.subtotal() %>" required><span>Setujui Usulan</span></label>
            <% if (v.bolehAwal()) { %>
              <label class="pilihan"><input type="radio" name="pilihan[<%= d.getId() %>]" value="AWAL" data-harga="<%= d.subtotal() %>" required><span>Tetap Gunakan Layanan Awal</span></label>
            <% } else { %>
              <p class="lembut">Maaf, layanan awal tidak bisa kami kerjakan untuk kondisi sepatu ini.</p>
            <% } %>
            <p class="galat"></p>
          </div>
        <% } %>
      </article>
    <% } %>

    <div class="total"><span>Total</span><strong id="total"></strong></div>
    <div class="deret">
      <button class="tombol" type="submit">Konfirmasi Pilihan</button>
      <a class="tombol garis" href="https://wa.me/<%= Pengaturan.WA %>" target="_blank" rel="noopener">Konsultasi WhatsApp</a>
    </div>
  </form>

  <h2>Tidak cocok dengan usulan kami?</h2>
  <p>Kamu boleh membatalkan pesanan ini. Belum ada biaya yang ditagihkan.</p><br>
  <%@include file="/WEB-INF/tombol-batal.jspf"%>
</main>
<script>
  // Total ini hanya untuk tampilan. Nilai resminya dihitung PHP.
  function hitungTotal() {
    var total = 0;
    for (var tetap of document.querySelectorAll("[data-tetap]")) total += Number(tetap.dataset.tetap);
    for (var pilihan of document.querySelectorAll("[data-harga]:checked")) total += Number(pilihan.dataset.harga);
    elemen("total").textContent = rupiah(total);
  }
  function konfirmasi(form) {
    if (periksaForm(form)) return true;
    pesan("Tentukan pilihan untuk setiap usulan", true);
    return false;
  }
  hitungTotal();
</script>
<%@include file="/WEB-INF/bawah.jspf"%>
