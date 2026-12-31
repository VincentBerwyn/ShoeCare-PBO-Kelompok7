<?php
// Aturan pesanan yang dipakai beberapa file: status, tenggat, tanggal, layanan, dan total.
require_once 'koneksi.php';

// Mengubah status pesanan dan mencatatnya di riwayat. $akunId diisi null jika diubah oleh sistem.
function ubahStatus($id, $status, $akunId, $waktu = '')
{
    if ($waktu === '') {
        $waktu = kini();
    }
    jalankan('UPDATE pesanan SET status=? WHERE id=?', [$status, $id]);
    jalankan('INSERT INTO riwayat (pesanan_id, status, waktu, pelaku_id) VALUES (?, ?, ?, ?)',
        [$id, $status, $waktu, $akunId]);
}

function tambah24Jam($waktu)
{
    return date('Y-m-d H:i:s', strtotime($waktu . ' +24 hours'));
}

// Mengambil pesanan dan memastikan statusnya sesuai.
// FOR UPDATE mengunci baris ini supaya tidak diproses dua kali bersamaan.
function ambilPesanan($id, $status)
{
    $pesanan = jalankan('SELECT * FROM pesanan WHERE id=? FOR UPDATE', [$id])->fetch();
    if (!$pesanan) {
        throw new AturanException('Pesanan tidak ditemukan.');
    }
    if ($pesanan['status'] !== $status) {
        throw new AturanException('Tindakan tidak tersedia untuk status pesanan saat ini.');
    }
    return $pesanan;
}

// Sama seperti ambilPesanan, ditambah pemeriksaan pemiliknya.
function ambilPesananSaya($id, $status, $akunId)
{
    $pesanan = ambilPesanan($id, $status);
    if ($pesanan['pelanggan_id'] != $akunId) {
        throw new AturanException('Pesanan tidak ditemukan.');
    }
    return $pesanan;
}

function waktuLunas($id)
{
    return jalankan("SELECT lunas FROM pembayaran WHERE pesanan_id=? AND status='LUNAS'", [$id])->fetchColumn();
}

function daftarDetail($id)
{
    return jalankan('SELECT * FROM detail WHERE pesanan_id=? ORDER BY id', [$id])->fetchAll();
}

// Menyimpan status KEDALUWARSA atau HANGUS jika batas waktunya sudah lewat.
function perbaruiTenggat($id)
{
    $pesanan = jalankan('SELECT * FROM pesanan WHERE id=?', [$id])->fetch();
    if (!$pesanan) {
        return;
    }
    if ($pesanan['status'] === 'MENUNGGU_PEMBAYARAN') {
        $batas = tambah24Jam($pesanan['final_pada']);
        if (kini() >= $batas) {
            ubahStatus($id, 'KEDALUWARSA', null, $batas);
        }
    }
    if ($pesanan['status'] === 'MENUNGGU_PENYERAHAN' && $pesanan['diterima'] === null) {
        $batas = tambah24Jam(waktuLunas($id));
        if (kini() > $batas) {
            ubahStatus($id, 'HANGUS', null, $batas);
        }
    }
    jalankan("UPDATE pembayaran SET status='KEDALUWARSA' WHERE pesanan_id=? AND status='MENUNGGU' AND berakhir<=?",
        [$id, kini()]);
}

// Tanggal bisa dipilih jika toko masih sempat buka dalam 24 jam setelah pembayaran.
function tanggalTersedia($tanggal, $lunas)
{
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $tanggal)) {
        return false;
    }
    $mulai = max($lunas, $tanggal . ' ' . JAM_BUKA . ':00');
    $akhir = min(tambah24Jam($lunas), $tanggal . ' ' . JAM_TUTUP . ':00');
    return $mulai < $akhir;
}

// ---------- Layanan yang dipilih ----------

// Menyalin nama dan harga layanan saat ini, supaya nota tidak berubah jika katalog diubah.
function simpanPilihan($detailId, $paket, $layananId, $kategori)
{
    $l = jalankan('SELECT * FROM layanan WHERE id=? AND kategori=? AND aktif=1', [$layananId, $kategori])->fetch();
    if (!$l) {
        throw new AturanException('Layanan tidak tersedia.');
    }
    jalankan('INSERT INTO pilihan (detail_id, layanan_id, paket, nama, kategori, tarif, hari) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [$detailId, $l['id'], $paket, $l['nama'], $l['kategori'], $l['tarif'], $l['hari']]);
}

// Menyimpan satu layanan utama dan semua tambahan dari form. $paket berisi AWAL atau USULAN.
function simpanPaket($detailId, $paket, $indeks)
{
    simpanPilihan($detailId, $paket, $_POST['utama'][$indeks], 'UTAMA');
    foreach ($_POST['tambahan'][$indeks] ?? [] as $layananId) {
        simpanPilihan($detailId, $paket, $layananId, 'TAMBAHAN');
    }
}

// Menjumlahkan harga dan hari setiap pasang dari paket yang disepakati.
function rincianFinal($id)
{
    return jalankan('SELECT detail.id, SUM(pilihan.tarif) AS subtotal, SUM(pilihan.hari) AS hari
        FROM detail
        JOIN verifikasi ON verifikasi.detail_id = detail.id
        JOIN pilihan ON pilihan.detail_id = detail.id AND pilihan.paket = verifikasi.pilihan
        WHERE detail.pesanan_id = ?
        GROUP BY detail.id', [$id])->fetchAll();
}

// Menetapkan total tagihan setelah semua pasang punya keputusan.
function finalisasi($id, $akunId)
{
    $total = 0;
    foreach (rincianFinal($id) as $r) {
        $total += $r['subtotal'];
    }
    jalankan('UPDATE pesanan SET total=?, final_pada=? WHERE id=?', [$total, kini(), $id]);
    ubahStatus($id, 'MENUNGGU_PEMBAYARAN', $akunId);
}

// Nomor urut pasang yang belum punya foto BEFORE atau AFTER. Hasilnya teks kosong jika sudah lengkap.
function pasangTanpaFoto($id, $jenis)
{
    $kurang = [];
    foreach (daftarDetail($id) as $n => $d) {
        $jumlah = jalankan('SELECT COUNT(*) FROM foto WHERE detail_id=? AND jenis=?', [$d['id'], $jenis])->fetchColumn();
        if ($jumlah == 0) {
            $kurang[] = 'ke-' . ($n + 1);
        }
    }
    return implode(', ', $kurang);
}
