// Form reservasi: menambah sepatu, menghitung total, dan menampilkan ringkasan.
// Harga di sini hanya untuk tampilan. PHP menghitung ulang dari database.

var form = elemen("form-reservasi");
var indeks = 0; // nomor pada nama isian: merek[0], merek[1], dan seterusnya

function semuaSepatu() {
  return document.querySelectorAll("#daftar-sepatu .sepatu");
}

// ---------- Menambah dan menghapus sepatu ----------

function tambahSepatu() {
  // Salin isian dari <template id="pola">, lalu ganti __i__ dengan nomor.
  var html = elemen("pola").innerHTML.replaceAll("__i__", indeks);
  elemen("daftar-sepatu").insertAdjacentHTML("beforeend", html);
  indeks++;
  hitungTotal();
}

function hapusSepatu(tombol) {
  tombol.closest(".sepatu").remove();
  hitungTotal();
}

// ---------- Menghitung harga ----------

// Menjumlahkan data-tarif atau data-hari dari layanan yang dipilih pada satu sepatu.
function jumlahkan(sepatu, nama) {
  var jumlah = 0;
  for (var input of sepatu.querySelectorAll(".pilihan input:checked")) {
    jumlah += Number(input.dataset[nama]);
  }
  return jumlah;
}

function hitungTotal() {
  var total = 0;
  var terlama = 0;
  var nomor = 0;
  for (var sepatu of semuaSepatu()) {
    nomor++;
    var harga = jumlahkan(sepatu, "tarif");
    var hari = jumlahkan(sepatu, "hari");
    total += harga;
    terlama = Math.max(terlama, hari);

    sepatu.querySelector("h2").textContent = "Pasang " + nomor;
    sepatu.querySelector(".tautan").hidden = semuaSepatu().length === 1;
    sepatu.querySelector(".hitungan").textContent = "Subtotal " + rupiah(harga) + ", waktu perawatan " + hari + " hari";
  }
  elemen("total").textContent = rupiah(total);
  elemen("total-ringkasan").textContent = rupiah(total);
  elemen("estimasi").textContent = "Estimasi pesanan " + terlama + " hari sejak semua sepatu diterima.";
}

// ---------- Ringkasan ----------

// Membuat satu elemen HTML berisi teks. textContent membuat isian pengguna aman ditampilkan.
function buat(tag, teks, kelas) {
  var el = document.createElement(tag);
  el.textContent = teks;
  el.className = kelas;
  return el;
}

function isi(sepatu, nama) {
  return sepatu.querySelector('[name^="' + nama + '["]').value;
}

function lanjut() {
  var nomor = 0;
  elemen("ringkasan").innerHTML = "";

  for (var sepatu of semuaSepatu()) {
    nomor++;
    if (!periksaForm(sepatu)) {
      pesan("Cek lagi data, foto, dan layanan utama untuk pasang ke-" + nomor, true);
      return;
    }
    var pasang = buat("article", "", "pasang");
    pasang.append(buat("h3", nomor + ". " + isi(sepatu, "merek") + " " + isi(sepatu, "model") + " " + isi(sepatu, "warna"), ""));
    for (var input of sepatu.querySelectorAll(".pilihan input:checked")) {
      pasang.append(buat("p", input.dataset.nama + " " + rupiah(input.dataset.tarif), "lembut"));
    }
    pasang.append(buat("strong", rupiah(jumlahkan(sepatu, "tarif")), ""));
    pasang.append(sepatu.querySelector(".foto").cloneNode(true));
    elemen("ringkasan").append(pasang);
  }
  location.hash = "ringkasan";
}

// Bagian isian dan ringkasan ditampilkan bergantian. Memakai #ringkasan supaya tombol Kembali di browser berfungsi.
function gantiTampilan() {
  var ringkasan = location.hash === "#ringkasan";
  elemen("bagian-sepatu").hidden = ringkasan;
  elemen("bagian-ringkasan").hidden = !ringkasan;
  elemen("pesan").hidden = true;
  window.scrollTo(0, 0);
}

function ajukan() {
  if (elemen("bagian-ringkasan").hidden) {
    lanjut();
    return false;
  }
  return periksaForm(elemen("bagian-ringkasan"));
}

// ---------- Dijalankan saat halaman dibuka ----------

if (location.hash === "#ringkasan") {
  history.replaceState(null, "", location.pathname + location.search);
}
tambahSepatu();

// Layanan yang dipilih dari katalog langsung ditandai.
var dariKatalog = form.querySelector('.pilihan input[value="' + form.dataset.layanan + '"]');
if (dariKatalog) {
  dariKatalog.checked = true;
}
hitungTotal();
form.addEventListener("change", hitungTotal);
window.addEventListener("hashchange", gantiTampilan);
