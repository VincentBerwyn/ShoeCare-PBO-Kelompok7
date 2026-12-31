<?php
// F08 Pengerjaan: mulai, ubah estimasi, unggah foto sesudah perawatan, dan selesaikan.
require_once 'sesi.php';
require_once 'status.php';
$admin = wajibLogin('ADMIN');
$aksi = isian('aksi');
$id   = (int) isian('pesanan_id');
$halaman = 'admin/proses.jsp?id=' . $id;

try {
    $db->beginTransaction();

    if ($aksi === 'mulai') {
        ambilPesanan($id, 'DALAM_ANTREAN');
        ubahStatus($id, 'DIPROSES', $admin['id']);
        $db->commit();
        kembali($halaman, 'Pengerjaan dimulai.');
    }

    if ($aksi === 'estimasi') {
        $pesanan = jalankan("SELECT * FROM pesanan WHERE id=? AND status IN ('DALAM_ANTREAN', 'DIPROSES')", [$id])->fetch();
        if (!$pesanan) {
            throw new AturanException('Estimasi tidak dapat diubah pada tahap ini.');
        }
        if (isian('estimasi') < substr($pesanan['diterima'], 0, 10)) {
            throw new AturanException('Tanggal estimasi tidak boleh sebelum tanggal diterima.');
        }
        jalankan('UPDATE pesanan SET estimasi=?, catatan_proses=? WHERE id=?',
            [isian('estimasi'), kosongJadiNull(isian('catatan')), $id]);
        $db->commit();
        kembali($halaman, 'Estimasi tersimpan.');
    }

    // Aksi "after" dan "selesai" sama-sama hanya untuk pesanan yang sedang diproses.
    ambilPesanan($id, 'DIPROSES');

    if ($aksi === 'after') {
        foreach (daftarDetail($id) as $d) {
            simpanFoto($d['id'], $d['id'], 'AFTER', $admin['id']);
        }
        $db->commit();
        kembali($halaman, 'Foto hasil ditambahkan.');
    }

    if ($aksi === 'selesai') {
        $kurang = pasangTanpaFoto($id, 'AFTER');
        if ($kurang !== '') {
            throw new AturanException("Foto hasil pasang $kurang belum ada.");
        }
        ubahStatus($id, 'SIAP_DIAMBIL', $admin['id']);
        $db->commit();
        kembali('admin/ambil.jsp?kode=' . $id, 'Semua pasangan siap diambil.');
    }

    throw new AturanException('Tindakan tidak dikenal.');
} catch (Throwable $e) {
    gagal($e, $halaman);
}
