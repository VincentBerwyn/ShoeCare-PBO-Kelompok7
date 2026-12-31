<?php
// F09 Pengambilan: menutup pesanan setelah semua sepatu diserahkan kembali.
require_once 'sesi.php';
require_once 'status.php';
$admin = wajibLogin('ADMIN');
$id = (int) isian('pesanan_id');
$halaman = 'admin/ambil.jsp?kode=' . $id;

try {
    $db->beginTransaction();
    ambilPesanan($id, 'SIAP_DIAMBIL');
    ubahStatus($id, 'SELESAI', $admin['id']);
    $db->commit();
} catch (Throwable $e) {
    gagal($e, $halaman);
}
kembali($halaman, 'Pesanan selesai.');
