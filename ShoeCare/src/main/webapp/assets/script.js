// FUNGSI BERSAMA UNTUK TAMPILAN
// Isi halaman dibuat oleh JSP. Berkas ini hanya mengurus menu, pemeriksaan form, foto, dan hitung mundur.
// Semua pemeriksaan diulang oleh PHP sebelum data disimpan.

function elemen(id) {
  return document.getElementById(id);
}

function rupiah(angka) {
  return "Rp" + Number(angka).toLocaleString("id-ID");
}

// Pesan di bagian atas halaman.
function pesan(teks, salah) {
  var kotak = elemen("pesan");
  kotak.textContent = teks;
  kotak.className = salah ? "pesan salah" : "pesan";
  kotak.hidden = false;
}

/* ---------- Menu ---------- */

function bukaMenu(tombol) {
  var terbuka = elemen("menu").classList.toggle("terbuka");
  tombol.setAttribute("aria-expanded", terbuka);
}

function tandaiHalaman() {
  for (var tautan of elemen("menu").querySelectorAll("a")) {
    if (tautan.href === location.href || (tautan.hash === "#layanan" && location.hash === "#tambahan")) {
      tautan.setAttribute("aria-current", "page");
    } else tautan.removeAttribute("aria-current");
  }
}

document.addEventListener("DOMContentLoaded", function () {
  elemen("menu").addEventListener("click", function () {
    elemen("menu").classList.remove("terbuka");
    document.querySelector(".tombol-menu").setAttribute("aria-expanded", "false");
  });
  window.addEventListener("hashchange", tandaiHalaman);
  tandaiHalaman();
  mulaiAnimasi();
});

/* ---------- Form ---------- */

function galat(input, teks) {
  input.closest(".kolom").querySelector(".galat").textContent = teks;
  if (teks) input.setAttribute("aria-invalid", "true");
  else input.removeAttribute("aria-invalid");
}

// Memeriksa semua kolom wajib di dalam form atau satu bagian form.
function periksaForm(form) {
  var kolom = form.querySelectorAll("input, textarea");
  var pertama = null;
  for (var i = 0; i < kolom.length; i++) {
    var input = kolom[i];
    if (!input.closest(".kolom") || input.closest("[hidden]")) continue;
    var teks = "";
    if (input.type === "radio" && input.validity.valueMissing) teks = "Pilih satu opsi";
    else if (input.type === "file" && !input.files.length && input.required) teks = "Pilih foto kondisi sepatu";
    else if (input.type === "date" && (input.validity.rangeUnderflow || input.validity.rangeOverflow)) teks = "Pilih tanggal yang masih tersedia";
    else if (input.validity.valueMissing || (input.required && input.type === "text" && !input.value.trim())) teks = "Bagian ini wajib diisi";
    else if (!input.checkValidity()) teks = "Isian belum sesuai";
    galat(input, teks);
    if (teks && !pertama) pertama = input;
  }
  if (pertama) pertama.focus();
  return pertama === null;
}

// Untuk form daftar dan profil.
function periksaAkun(form) {
  if (!periksaForm(form)) return false;
  if (form.sandi.value !== form.konfirmasi.value) {
    galat(form.konfirmasi, "Konfirmasi tidak sama");
    form.konfirmasi.focus();
    return false;
  }
  return true;
}

// Pesan salah hilang begitu isian pada kolom itu diperbaiki.
document.addEventListener("input", function (kejadian) {
  var kolom = kejadian.target.closest(".kolom");
  if (!kolom) return;
  for (var input of kolom.querySelectorAll("[aria-invalid]")) galat(input, "");
});

/* ---------- Kotak pertanyaan di dalam aplikasi ---------- */

var formDitanya = null; // form yang sedang menunggu jawaban

function jawabYa() {
  elemen("dialog-tanya").close();
  formDitanya.dataset.yakin = "ya";
  formDitanya.requestSubmit();
}

function jawabTidak() {
  elemen("dialog-tanya").close();
}

document.addEventListener("submit", function (kejadian) {
  var form = kejadian.target;
  if (kejadian.defaultPrevented) return;

  // Form dengan data-tanya tidak langsung dikirim, tetapi bertanya dulu.
  if (form.dataset.tanya && !form.dataset.yakin) {
    kejadian.preventDefault();
    formDitanya = form;
    elemen("isi-tanya").textContent = form.dataset.tanya;
    elemen("dialog-tanya").showModal();
    return;
  }

  // Mencegah form terkirim dua kali karena tombol ditekan berulang.
  if (kejadian.target.dataset.terkirim) {
    kejadian.preventDefault();
    return;
  }
  kejadian.target.dataset.terkirim = "ya";
});
window.addEventListener("pageshow", function () {
  for (var form of document.forms) {
    delete form.dataset.terkirim;
    delete form.dataset.yakin;
  }
});

/* ---------- Foto ---------- */

var MAKS_FOTO = 5 * 1024 * 1024;

// Berkas rusak atau berkas lain yang diganti namanya menjadi .jpg akan ditolak.
async function bisaDibuka(berkas) {
  if (berkas.type.indexOf("image/") !== 0) return false;
  var gambar = new Image();
  gambar.src = URL.createObjectURL(berkas);
  try {
    await gambar.decode();
    return true;
  } catch {
    return false;
  } finally {
    URL.revokeObjectURL(gambar.src);
  }
}

// Pratinjau foto sebelum formulir dikirim. Mengembalikan true jika semua foto bisa dipakai.
async function pratinjau(input) {
  var kotak = input.closest(".kolom").querySelector(".foto");
  var berkas = input.files;
  var salah = "";
  if (berkas.length > 3) salah = "Maksimal 3 foto. Pilih ulang fotonya.";
  for (var i = 0; i < berkas.length && !salah; i++) {
    if (berkas[i].size > MAKS_FOTO) salah = berkas[i].name + " lebih dari 5 MB. Pilih foto lain.";
    else if (!(await bisaDibuka(berkas[i]))) salah = berkas[i].name + " tidak bisa dibuka sebagai gambar. Pilih foto lain.";
  }
  if (input.files !== berkas) return false; // Pengguna sudah memilih foto lain.
  kotak.querySelectorAll("img").forEach(function (img) { URL.revokeObjectURL(img.src); });
  if (salah) input.value = "";
  galat(input, salah);
  kotak.innerHTML = "";
  for (var j = 0; j < input.files.length; j++) {
    kotak.innerHTML += '<figure><img src="' + URL.createObjectURL(input.files[j]) + '" alt="Pratinjau foto ' + (j + 1) + '"></figure>';
  }
  return !salah && input.files.length > 0;
}

// Foto hasil langsung diunggah begitu dipilih.
async function unggahLangsung(input) {
  if (await pratinjau(input)) input.form.requestSubmit();
}

/* ---------- Hitung mundur QR ---------- */

function hitungMundur(id) {
  var tempat = elemen(id);
  var selesai = Date.now() + Number(tempat.dataset.detik) * 1000;
  function perbarui() {
    var detik = Math.max(0, Math.ceil((selesai - Date.now()) / 1000));
    var sisa = detik % 60;
    tempat.textContent = Math.floor(detik / 60) + "." + (sisa < 10 ? "0" : "") + sisa;
    if (detik === 0) {
      clearInterval(jam);
      setTimeout(function () { location.reload(); }, 1000);
    }
  }
  var jam = setInterval(perbarui, 1000);
  perbarui();
}

/* ---------- Animasi saat digulir ---------- */

function mulaiAnimasi() {
  var bagian = document.querySelectorAll(".muncul");
  if (!window.IntersectionObserver) {
    bagian.forEach(function (el) { el.classList.add("terlihat"); });
    return;
  }
  var pengamat = new IntersectionObserver(function (daftar) {
    for (var i = 0; i < daftar.length; i++) {
      if (daftar[i].isIntersecting) daftar[i].target.classList.add("terlihat");
    }
  }, { threshold: 0.12 });
  for (var i = 0; i < bagian.length; i++) pengamat.observe(bagian[i]);
}
