<%@include file="/WEB-INF/awal.jspf"%>
<%
    List<Layanan> katalog = (List<Layanan>) request.getAttribute("daftarLayanan");
    Layanan l = (Layanan) request.getAttribute("layanan");

    if (katalog == null) {
        response.sendRedirect("KatalogServlet");
        return;
    }
    String judul = "Cuci dan perawatan sepatu";
    if (l != null) {
        judul = l.getNama();
    }
%>
<%@include file="/WEB-INF/atas.jspf"%>
<main class="penuh">

<% if (request.getParameter("id") != null && l == null) { %>
  <section class="isi rincian-layanan">
    <div><h1>Layanan tidak tersedia</h1><a class="tombol" href="KatalogServlet#layanan">Lihat Layanan Lain</a></div>
  </section>

<% } else if (l != null) { %>
  <section class="isi rincian-layanan">
    <a class="perbesar" href="assets/images/<%= aman(l.getGambar()) %>" target="_blank" rel="noopener">
      <img src="assets/images/<%= aman(l.getGambar()) %>" alt="Sebelum dan sesudah <%= aman(l.getNama()) %>">Perbesar gambar ↗
    </a>
    <div>
      <a class="tautan" href="KatalogServlet#layanan">← Kembali ke katalog</a>
      <h1><%= aman(l.getNama()) %></h1>
      <p><%= aman(l.getDeskripsi()) %></p>

      <% if (l.getArea() != null) { %>
        <h2>Area yang dirawat</h2>
        <p><%= aman(l.getArea()) %></p>
      <% } %>

      <% if (!l.daftarProses().isEmpty()) { %>
        <h2>Prosesnya</h2>
        <ol class="langkah">
          <% for (String langkah : l.daftarProses()) { %><li><%= aman(langkah) %></li><% } %>
        </ol>
      <% } %>

      <dl>
        <dt>Kategori</dt><dd><%= status(l.getKategori()) %></dd>
        <dt>Harga per pasang</dt><dd><%= rupiah(l.getTarif()) %></dd>
        <dt>Durasi</dt><dd><%= durasi(l) %></dd>
      </dl>

      <% if (!l.isUtama()) { %><p class="lembut">Pilih juga satu layanan utama saat reservasi.</p><% } %>
      <div class="deret">
        <% if (akun instanceof Admin) { %>
          <a class="tombol" href="admin/layanan.jsp?id=<%= l.getId() %>">Kelola Layanan</a>
        <% } else { %>
          <a class="tombol" href="reservasi.jsp?layanan=<%= l.getId() %>">Pesan Layanan</a>
        <% } %>
        <a class="tombol garis" href="https://wa.me/<%= Pengaturan.WA %>?text=Halo+ShoeCare,+saya+ingin+bertanya+tentang+layanan." target="_blank" rel="noopener">Konsultasi WhatsApp</a>
      </div>
    </div>
  </section>

<% } else { %>
  <div class="latar">
    <section class="isi pembuka">
      <div class="pembuka-teks">
        <h1>Sepatu favoritmu<br><span>bersih lagi.</span></h1>
        <p>Pilih perawatan yang cocok, kirim foto sepatumu, lalu pantau prosesnya sampai siap diambil.</p>
        <div class="deret">
          <a class="tombol" href="#layanan">Lihat Layanan <span aria-hidden="true">↓</span></a>
          <a class="tautan" href="#alur">Cara Pesan</a>
        </div>
      </div>
      <figure class="contoh">
        <div class="pembanding" id="pembanding">
          <div class="sesudah"></div>
          <div class="sebelum"></div>
          <span class="pemisah" aria-hidden="true"></span>
          <input type="range" min="0" max="100" value="50" aria-label="Geser untuk membandingkan sol sebelum dan sesudah Unyellowing"
            oninput="elemen('pembanding').style.setProperty('--posisi', this.value + '%')">
        </div>
        <figcaption><span>Sebelum</span>Geser untuk membandingkan<span>Sesudah</span></figcaption>
      </figure>
    </section>
  </div>

  <section class="isi bagian" id="layanan">
    <div class="judul-bagian muncul">
      <h2>Layanan utama</h2>
      <p>Pilih satu untuk setiap pasang sepatu.</p>
    </div>
    <div class="katalog" id="utama">
      <% for (Layanan k : katalog) {
          if (k.isUtama()) { %>
        <%@include file="/WEB-INF/kartu-layanan.jspf"%>
      <%  }
         } %>
    </div>
  </section>

  <section class="isi bagian" id="tambahan">
    <div class="judul-bagian muncul">
      <h2>Layanan tambahan</h2>
      <p>Boleh pilih lebih dari satu atau lewati kalau belum perlu.</p>
    </div>
    <div class="katalog" id="ekstra">
      <% for (Layanan k : katalog) {
          if (!k.isUtama()) { %>
        <%@include file="/WEB-INF/kartu-layanan.jspf"%>
      <%  }
         } %>
    </div>
  </section>

  <section class="isi bagian alur" id="alur">
    <a class="muncul perbesar" href="assets/images/proses-bisnis.webp" target="_blank" rel="noopener">
      <img loading="lazy" src="assets/images/proses-bisnis.webp" alt="Alur reservasi, verifikasi, pembayaran, dokumentasi, perawatan, dan pengambilan sepatu">
      Perbesar gambar alur ↗
    </a>
    <div class="muncul">
      <h2>Cara pesan di ShoeCare</h2>
      <ol>
        <li><strong>Ceritakan kondisi sepatumu</strong><span>Isi merek dan warna, unggah 1–3 foto, lalu pilih perawatan dan tanggal penyerahan.</span></li>
        <li><strong>Cek rekomendasi kami</strong><span>Kami periksa fotonya dulu. Kalau ada usulan perubahan, kamu bisa meninjaunya sebelum membayar.</span></li>
        <li><strong>Bayar dalam satu tagihan</strong><span>Selesaikan pembayaran dalam 24 jam setelah harga disepakati. Simpan nota digitalmu.</span></li>
        <li><strong>Antar sepatu dan pantau hasilnya</strong><span>Serahkan semua pasang dalam 24 jam setelah lunas. Cek progres dan foto sebelum serta sesudah perawatan di akunmu.</span></li>
        <li><strong>Ambil saat sudah siap</strong><span>Tunjukkan kembali kode di nota saat mengambil sepatu.</span></li>
      </ol>
    </div>
  </section>
<% } %>
</main>
<%@include file="/WEB-INF/bawah.jspf"%>
