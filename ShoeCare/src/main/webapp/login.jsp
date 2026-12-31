<%@include file="/WEB-INF/awal.jspf"%>
<%
    if (akun instanceof Admin) {
        response.sendRedirect("DashboardServlet");
        return;
    }
    if (akun instanceof Pelanggan) {
        response.sendRedirect("profil.jsp");
        return;
    }

    // Halaman yang tadi ingin dibuka, supaya bisa kembali setelah login.
    String tuju = "";
    if (request.getParameter("tuju") != null) {
        tuju = request.getParameter("tuju");
    }
    String bawaTuju = "tuju=" + java.net.URLEncoder.encode(tuju, "UTF-8");
    String judul = "Masuk";
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main class="sempit">

<% if (request.getParameter("daftar") == null) { %>
  <h1>Masuk</h1>
  <p>Masuk untuk memesan perawatan dan memantau sepatumu.</p>
  <form method="post" action="<%= php %>akun.php" onsubmit="return periksaForm(this)" novalidate>
    <input type="hidden" name="aksi" value="masuk">
    <input type="hidden" name="tuju" value="<%= aman(tuju) %>">
    <div class="kolom">
      <label>Email *<input type="email" name="email" required maxlength="150"></label>
      <p class="galat"></p>
    </div>
    <div class="kolom">
      <label>Kata sandi *<input type="password" name="sandi" required></label>
      <p class="galat"></p>
    </div>
    <button class="tombol" type="submit">Masuk</button>
  </form>
  <br>
  <p>Belum punya akun? <a href="login.jsp?daftar=1&amp;<%= bawaTuju %>">Daftar</a></p>

<% } else { %>
  <h1>Daftar akun</h1>
  <p>Semua kolom bertanda * wajib diisi.</p>
  <form method="post" action="<%= php %>akun.php" onsubmit="return periksaAkun(this)" novalidate>
    <input type="hidden" name="aksi" value="daftar">
    <input type="hidden" name="tuju" value="<%= aman(tuju) %>">
    <div class="kolom">
      <label>Nama *<input type="text" name="nama" required maxlength="100"></label>
      <p class="galat"></p>
    </div>
    <div class="kolom">
      <label>Nomor WhatsApp *<input type="tel" name="wa" required pattern="\+?[0-9 ]{9,19}"></label>
      <p class="galat"></p>
    </div>
    <div class="kolom">
      <label>Email *<input type="email" name="email" required maxlength="150"></label>
      <p class="galat"></p>
    </div>
    <div class="kolom">
      <label>Kata sandi *<input type="password" name="sandi" required minlength="8"></label>
      <p class="lembut">Minimal 8 karakter.</p>
      <p class="galat"></p>
    </div>
    <div class="kolom">
      <label>Konfirmasi kata sandi *<input type="password" name="konfirmasi" required></label>
      <p class="galat"></p>
    </div>
    <button class="tombol" type="submit">Daftar</button>
  </form>
  <br>
  <p>Sudah punya akun? <a href="login.jsp?<%= bawaTuju %>">Masuk</a></p>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
