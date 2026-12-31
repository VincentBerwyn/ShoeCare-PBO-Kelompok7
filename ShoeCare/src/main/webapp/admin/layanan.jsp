<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/admin.jspf"%>
<%
    Layanan ubah = data.layanan(angka(request.getParameter("id")));
    boolean bukaForm = request.getParameter("tambah") != null;
    String judulForm = "Tambah layanan";
    if (ubah != null) {
        bukaForm = true;
        judulForm = "Sunting " + ubah.getNama();
    } else {
        ubah = new Layanan(0, "", "", "", 0, 1, true);
    }
    String judul = "Katalog layanan";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main>
  <div class="kepala-halaman">
    <h1>Katalog layanan</h1>
    <a class="tombol" href="layanan.jsp?tambah=1">Tambah</a>
  </div>
  <p>Perubahan hanya berlaku untuk pengajuan baru. Nota lama tidak berubah.</p>

  <% if (bukaForm) { %>
    <form class="sempit" method="post" action="<%= php %>layanan.php" onsubmit="return periksaForm(this)" novalidate>
      <h2><%= aman(judulForm) %></h2>
      <input type="hidden" name="aksi" value="simpan">
      <input type="hidden" name="id" value="<%= ubah.getId() %>">
      <div class="kolom">
        <label>Nama *<input type="text" name="nama" required maxlength="100" value="<%= aman(ubah.getNama()) %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Deskripsi *<textarea name="deskripsi" rows="3" required maxlength="1000"><%= aman(ubah.getDeskripsi()) %></textarea></label>
        <p class="lembut">Kalimat pertama tampil di katalog.</p>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Area yang dirawat<input type="text" name="area" maxlength="255" value="<%= aman(ubah.getArea()) %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Proses<textarea name="proses" rows="3" maxlength="2000"><%= aman(ubah.getProses()) %></textarea></label>
        <p class="lembut">Tulis satu langkah per baris. Area dan proses tampil di halaman detail.</p>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <p class="label">Kategori *</p>
        <label class="pilihan"><input type="radio" name="kategori" value="UTAMA" required <%= ubah.getKategori().equals("UTAMA") ? "checked" : "" %>><span>Utama</span></label>
        <label class="pilihan"><input type="radio" name="kategori" value="TAMBAHAN" required <%= ubah.getKategori().equals("TAMBAHAN") ? "checked" : "" %>><span>Tambahan</span></label>
        <p class="galat"></p>
      </div>
      <div class="dua">
        <div class="kolom">
          <label>Tarif (Rp) *<input type="number" name="tarif" required min="0" max="100000000" value="<%= ubah.getTarif() %>"></label>
          <p class="galat"></p>
        </div>
        <div class="kolom">
          <label>Durasi (hari) *<input type="number" name="hari" required min="0" max="365" value="<%= ubah.getHari() %>"></label>
          <p class="galat"></p>
        </div>
      </div>
      <div class="deret">
        <button class="tombol" type="submit">Simpan</button>
        <a class="tombol garis" href="layanan.jsp">Batal</a>
      </div>
    </form>
  <% } %>

  <ul class="daftar">
    <% for (Layanan l : data.semuaLayanan()) { %>
      <li>
        <div><h3><%= aman(l.getNama()) %></h3><span class="status"><%= l.isAktif() ? "Aktif" : "Nonaktif" %></span></div>
        <div><p>ID <%= l.getId() %>, <%= status(l.getKategori()) %>, <%= durasi(l) %></p></div>
        <strong><%= rupiah(l.getTarif()) %></strong>
        <div class="deret">
          <a class="tombol garis" href="layanan.jsp?id=<%= l.getId() %>">Sunting</a>
          <form method="post" action="<%= php %>layanan.php" <% if (l.isAktif()) { %>data-tanya="Nonaktifkan layanan <%= aman(l.getNama()) %>? Pelanggan tidak bisa memilihnya untuk pesanan baru."<% } %>>
            <input type="hidden" name="id" value="<%= l.getId() %>">
            <% if (l.isAktif()) { %>
              <input type="hidden" name="aksi" value="nonaktif">
              <button class="tombol garis" type="submit">Nonaktifkan</button>
            <% } else { %>
              <input type="hidden" name="aksi" value="aktif">
              <button class="tombol garis" type="submit">Aktifkan</button>
            <% } %>
          </form>
        </div>
      </li>
    <% } %>
  </ul>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
