<%@include file="/WEB-INF/awal.jspf"%>
<%@include file="/WEB-INF/pelanggan.jspf"%>
<%
    String judul = "Reservasi";
    List<Layanan> katalog = data.layananAktif();
    List<Layanan> belumPilih = new ArrayList<>();

    List<LocalDate> tanggal = Pengaturan.pilihanTanggal();
    LocalDate tanggalAwal = tanggal.get(0);
    LocalDate tanggalAkhir = tanggal.get(tanggal.size() - 1);
%>
<%@include file="/WEB-INF/atas.jspf"%>

<%-- Contoh isian satu pasang. reservasi.js menyalinnya setiap kali Tambah Sepatu ditekan
     dan mengganti __i__ dengan nomor urut 0, 1, 2, dan seterusnya. --%>
<template id="pola">
  <fieldset class="sepatu">
    <div class="baris"><h2></h2><button class="tautan" type="button" onclick="hapusSepatu(this)">Hapus</button></div>
    <div class="dua">
      <div class="kolom"><label>Merek *<input type="text" name="merek[__i__]" maxlength="80" required></label><p class="galat"></p></div>
      <div class="kolom"><label>Warna *<input type="text" name="warna[__i__]" maxlength="60" required></label><p class="galat"></p></div>
      <div class="kolom"><label>Model (opsional)<input type="text" name="model[__i__]" maxlength="100"></label><p class="galat"></p></div>
      <div class="kolom"><label>Ukuran (opsional)<input type="text" name="ukuran[__i__]" maxlength="15"></label><p class="galat"></p></div>
    </div>
    <%= kolomFoto("foto[__i__][]", "Foto kondisi awal (pilih 1–3 gambar sekaligus)", "pratinjau") %>
    <div class="kolom"><p class="label">Layanan utama (pilih satu) *</p><%= pilihanLayanan(katalog, Layanan.UTAMA, "utama[__i__]", belumPilih) %><p class="galat"></p></div>
    <div class="kolom"><p class="label">Layanan tambahan (opsional, boleh lebih dari satu)</p><%= pilihanLayanan(katalog, Layanan.TAMBAHAN, "tambahan[__i__][]", belumPilih) %><p class="galat"></p></div>
    <div class="kolom"><label>Catatan (opsional)<textarea placeholder="Misalnya, ada noda kopi di ujung sepatu kiri." name="catatan[__i__]" rows="2" maxlength="1000"></textarea></label><p class="galat"></p></div>
    <p class="hitungan" aria-live="polite"></p>
  </fieldset>
</template>

<main class="sedang">
  <form method="post" action="<%= php %>reservasi.php" enctype="multipart/form-data" id="form-reservasi" onsubmit="return ajukan()" data-layanan="<%= angka(request.getParameter("layanan")) %>" novalidate>
    <section id="bagian-sepatu">
      <h1>Pesan perawatan</h1>
      <p>Isi merek dan warna, lalu pilih 1–3 foto kondisi awal untuk setiap pasang. Kolom bertanda * wajib diisi.</p>
      <div id="daftar-sepatu"></div>
      <button class="tombol garis" type="button" onclick="tambahSepatu()">Tambah Sepatu</button>
      <div class="total"><span>Total sementara</span><strong id="total"></strong></div>
      <p class="lembut" id="estimasi"></p>
      <button class="tombol" type="button" onclick="lanjut()">Lanjut ke Ringkasan</button>
    </section>

    <section id="bagian-ringkasan" hidden>
      <h1>Ringkasan pesanan</h1>
      <div id="ringkasan"></div>
      <div class="total"><span>Total sementara</span><strong id="total-ringkasan"></strong></div>
      <div class="kolom">
        <label>Tanggal penyerahan *<input type="date" name="tanggal" required min="<%= tanggalAwal %>" max="<%= tanggalAkhir %>"></label>
        <p class="lembut">Satu tanggal untuk semua pasang. Jam buka <%= jamBuka() %>. Tersedia <%= waktu(tanggalAwal) %> sampai <%= waktu(tanggalAkhir) %>.</p>
        <p class="galat"></p>
      </div>
      <div class="deret">
        <button class="tombol" type="submit">Ajukan Reservasi</button>
        <button class="tombol garis" type="button" onclick="history.back()">Kembali</button>
      </div>
    </section>
  </form>
</main>
<script src="assets/reservasi.js"></script>
<%@include file="/WEB-INF/bawah.jspf"%>
