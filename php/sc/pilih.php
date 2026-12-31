<?php
// F04 Tanggapan: pelanggan memilih layanan AWAL atau USULAN.
require_once 'sesi.php';
require_once 'status.php';
$akun = wajibLogin('PELANGGAN');
$id = (int) isian('pesanan_id');

try {
    $db->beginTransaction();
    ambilPesananSaya($id, 'MENUNGGU_PERSETUJUAN', $akun['id']);

    $daftar = jalankan('SELECT verifikasi.* FROM verifikasi JOIN detail ON detail.id=verifikasi.detail_id
        WHERE detail.pesanan_id=? AND verifikasi.pilihan IS NULL', [$id])->fetchAll();

    foreach ($daftar as $v) {
        $pilihan = $_POST['pilihan'][$v['detail_id']] ?? '';
        if ($pilihan !== 'AWAL' && $pilihan !== 'USULAN') {
            throw new AturanException('Tentukan pilihan untuk setiap usulan.');
        }
        if ($pilihan === 'AWAL' && $v['hasil'] === 'TIDAK_LAYAK') {
            throw new AturanException('Layanan awal tidak dapat dikerjakan untuk salah satu pasangan.');
        }
        jalankan('UPDATE verifikasi SET pilihan=? WHERE detail_id=?', [$pilihan, $v['detail_id']]);
    }

    finalisasi($id, $akun['id']);
    $db->commit();
} catch (Throwable $e) {
    gagal($e, 'pesanan.jsp?id=' . $id);
}
kembali('bayar.jsp?id=' . $id, 'Layanan disepakati. Silakan lanjut ke pembayaran.');
