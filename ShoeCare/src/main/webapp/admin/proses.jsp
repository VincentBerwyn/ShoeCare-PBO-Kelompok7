<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%
    List<Pesanan> kerja = new ArrayList<>();
    List<Pesanan> semua = data.semuaPesanan();
    kerja.addAll(menurutStatus(semua, Pesanan.DALAM_ANTREAN));
    kerja.addAll(menurutStatus(semua, Pesanan.DIPROSES));
    kerja.sort(new DiterimaComparator());

    Pesanan p = null;
    for (Pesanan q : kerja) {
        if (q.getId() == angka(request.getParameter("id"))) {
            p = q;
        }
    }
    String judul = "Pengerjaan";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (p == null) { %>
  <h1>Pengerjaan</h1>
  <ul class="daftar">
    <% for (Pesanan q : kerja) { %><%= barisPesanan(q, "Buka", "proses.jsp?id=" + q.getId()) %><% } %>
    <% if (kerja.isEmpty()) { %><%= kosong("Belum ada pekerjaan") %><% } %>
  </ul>

<% } else {
    ProsesLaundry proses = p.getProses();
    boolean diproses = p.getStatus().equals(Pesanan.DIPROSES);
    int nomor = 0; %>
  <a class="tautan" href="proses.jsp">Kembali ke daftar</a>
  <h1><%= p.judul() %></h1>
  <p><%= tandaStatus(p.getStatus()) %></p>
  <div class="dua-sisi">
    <div>
      <% for (DetailPesanan d : p.getDaftarDetail()) {
          nomor++; %>
        <article class="pasang">
          <%= isiPasang(d, nomor) %>
          <div class="foto"><%= foto(d, DokumentasiFoto.BEFORE) %><%= foto(d, DokumentasiFoto.AFTER) %></div>
          <% if (diproses && !d.adaFoto(DokumentasiFoto.AFTER)) { %>
            <p class="peringatan">Foto hasil pasang ke-<%= nomor %> belum ada</p>
            <form method="post" action="<%= php %>proses.php" enctype="multipart/form-data" novalidate>
              <input type="hidden" name="aksi" value="after">
              <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
              <%= kolomFoto("foto[" + d.getId() + "][]", "Unggah foto setelah perawatan", "unggahLangsung") %>
            </form>
          <% } %>
        </article>
      <% } %>

      <% if (p.bolehMulai()) { %>
        <form method="post" action="<%= php %>proses.php">
          <input type="hidden" name="aksi" value="mulai">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <button class="tombol" type="submit">Mulai Pengerjaan</button>
        </form>
      <% } else if (proses.siapDiambil(p.getDaftarDetail())) { %>
        <form method="post" action="<%= php %>proses.php">
          <input type="hidden" name="aksi" value="selesai">
          <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
          <button class="tombol" type="submit">Selesaikan Pengerjaan</button>
        </form>
      <% } %>
    </div>

    <form method="post" action="<%= php %>proses.php" onsubmit="return periksaForm(this)" novalidate>
      <input type="hidden" name="aksi" value="estimasi">
      <input type="hidden" name="pesanan_id" value="<%= p.getId() %>">
      <h2>Estimasi</h2>
      <p class="lembut">Diterima <%= waktu(proses.getDiterima()) %>. Estimasi awal <%= waktu(proses.estimasiAwal(p.getDaftarDetail())) %>.</p>
      <br>
      <div class="kolom">
        <label>Tanggal selesai *<input type="date" name="estimasi" required min="<%= proses.getDiterima().toLocalDate() %>" value="<%= proses.getEstimasi() %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Catatan pengerjaan<textarea name="catatan" rows="3" maxlength="1000"><%= aman(proses.getCatatan()) %></textarea></label>
        <p class="galat"></p>
      </div>
      <button class="tombol garis" type="submit">Simpan Estimasi</button>
    </form>
  </div>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
