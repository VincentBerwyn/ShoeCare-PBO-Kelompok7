<?php
// Menggambar QR milik akun yang sedang login. Isi QR adalah alamat halaman transaksi.
require_once 'sesi.php';
require_once 'qrlib.php';

$akun = akunAktif();
$token = $_GET['t'] ?? '';
$ada = false;
if ($akun) {
    $ada = jalankan("SELECT pembayaran.id FROM pembayaran JOIN pesanan ON pesanan.id=pembayaran.pesanan_id
        WHERE pembayaran.token=? AND pembayaran.status='MENUNGGU' AND pesanan.pelanggan_id=?",
        [$token, $akun['id']])->fetch();
}
if (!$ada) {
    http_response_code(404);
    exit('QR tidak tersedia.');
}

header('Content-Type: image/svg+xml');
echo svgQr(URL_JAVA . 'transaksi.jsp?t=' . $token);
