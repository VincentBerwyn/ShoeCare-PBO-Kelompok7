<?php
// Membatalkan pesanan yang belum dibayar. Bisa dilakukan pelanggan pemiliknya atau admin.
require_once 'sesi.php';
require_once 'status.php';

$akun = akunAktif();
if (!$akun) {
    kembali('LoginServlet?logout=login', 'Silakan masuk terlebih dahulu.', 'gagal');
}

$id = (int) isian('pesanan_id');
$halaman = 'riwayat.jsp?id=' . $id;
if ($akun['peran'] === 'ADMIN') {
    $halaman = 'admin/pesanan.jsp?id=' . $id;
}

try {
    perbaruiTenggat($id);
    $db->beginTransaction();

    $pesanan = jalankan('SELECT * FROM pesanan WHERE id=? FOR UPDATE', [$id])->fetch();
    if (!$pesanan) {
        throw new AturanException('Pesanan tidak ditemukan.');
    }
    if ($akun['peran'] === 'PELANGGAN' && $pesanan['pelanggan_id'] != $akun['id']) {
        throw new AturanException('Pesanan tidak ditemukan.');
    }

    $belumDibayar = ['MENUNGGU_VERIFIKASI', 'MENUNGGU_PERSETUJUAN', 'MENUNGGU_PEMBAYARAN'];
    if (!in_array($pesanan['status'], $belumDibayar)) {
        throw new AturanException('Pesanan ini sudah tidak bisa dibatalkan.');
    }

    // QR yang masih aktif ikut ditutup supaya tidak bisa dibayar.
    jalankan("UPDATE pembayaran SET status='DIBATALKAN' WHERE pesanan_id=? AND status='MENUNGGU'", [$id]);
    ubahStatus($id, 'DIBATALKAN', $akun['id']);
    $db->commit();
} catch (Throwable $e) {
    gagal($e, $halaman);
}
kembali($halaman, 'Pesanan dibatalkan. Tidak ada biaya yang ditagihkan.');
