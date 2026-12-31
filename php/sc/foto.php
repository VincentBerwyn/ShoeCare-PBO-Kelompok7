<?php
// Menampilkan satu foto. Yang boleh melihat hanya admin dan pemilik pesanan.
require_once 'sesi.php';

$akun = akunAktif();
$foto = jalankan('SELECT foto.lokasi, pesanan.pelanggan_id FROM foto
    JOIN detail ON detail.id=foto.detail_id
    JOIN pesanan ON pesanan.id=detail.pesanan_id
    WHERE foto.id=?', [$_GET['id'] ?? 0])->fetch();

$boleh = false;
if ($akun && $foto) {
    $boleh = $akun['peran'] === 'ADMIN' || $foto['pelanggan_id'] == $akun['id'];
}
if (!$boleh) {
    http_response_code(404);
    exit('Foto tidak ditemukan.');
}

$file = FOLDER_FOTO . $foto['lokasi'];
header('Content-Type: ' . mime_content_type($file));
readfile($file);
