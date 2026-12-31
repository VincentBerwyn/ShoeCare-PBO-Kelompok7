<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<% String judul = "Beranda"; %>
<%@include file="/WEB-INF/atas.jspf"%>
<main>

<% if (request.getParameter("ubah") == null) { %>
  <div class="kepala-halaman">
    <h1>Halo, <%= aman(pelanggan.getNama()) %></h1>
    <a class="tombol" href="reservasi.jsp">Buat Reservasi</a>
  </div>
  <h2>Pesanan aktif</h2>
  <ul class="daftar">
    <%
        String daftar = "";
        for (Pesanan p : data.pesananPelanggan(pelanggan.getId())) {
            if (!p.sudahBerakhir()) {
                daftar += barisPesanan(p, "Buka Detail", "pesanan.jsp?id=" + p.getId());
            }
        }
        if (daftar.isEmpty()) {
            daftar = kosong("Belum ada pesanan");
        }
    %>
    <%= daftar %>
  </ul>
  <p><a href="pesanan.jsp">Pesanan Saya</a> &nbsp; <a href="riwayat.jsp">Riwayat</a> &nbsp; <a href="profil.jsp?ubah=1">Profil</a></p>

<% } else { %>
  <section class="sempit">
    <h1>Profil</h1>
    <form method="post" action="<%= php %>akun.php" onsubmit="return periksaAkun(this)" novalidate>
      <input type="hidden" name="aksi" value="profil">
      <div class="kolom">
        <label>Nama *<input type="text" name="nama" required maxlength="100" value="<%= aman(pelanggan.getNama()) %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Nomor WhatsApp *<input type="tel" name="wa" required pattern="\+?[0-9 ]{9,19}" value="<%= aman(pelanggan.getWa()) %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Email *<input type="email" name="email" required maxlength="150" value="<%= aman(pelanggan.getEmail()) %>"></label>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Kata sandi baru<input type="password" name="sandi" minlength="8"></label>
        <p class="lembut">Kosongkan bila tidak ingin mengganti.</p>
        <p class="galat"></p>
      </div>
      <div class="kolom">
        <label>Konfirmasi kata sandi baru<input type="password" name="konfirmasi"></label>
        <p class="galat"></p>
      </div>
      <button class="tombol" type="submit">Simpan</button>
    </form>
  </section>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
