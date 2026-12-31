<?php
// F03 Reservasi: menyimpan pesanan, semua pasang sepatu, layanan, dan fotonya.
require_once 'sesi.php';
require_once 'status.php';
$akun = wajibLogin('PELANGGAN');

try {
    // beginTransaction: semua tersimpan bersama, atau tidak sama sekali.
    $db->beginTransaction();

    if (empty($_POST['merek'])) {
        throw new AturanException('Data tidak terbaca. Total ukuran foto mungkin terlalu besar.');
    }
    $tanggal = isian('tanggal');
    if (!tanggalTersedia($tanggal, kini())) {
        throw new AturanException('Pilih tanggal yang masih tersedia.');
    }

    jalankan("INSERT INTO pesanan (pelanggan_id, dibuat, tanggal, status) VALUES (?, ?, ?, 'MENUNGGU_VERIFIKASI')",
        [$akun['id'], kini(), $tanggal]);
    $id = $db->lastInsertId();

    $nomor = 0;
    foreach ($_POST['merek'] as $i => $merek) {
        $nomor++;
        $merek = trim($merek);
        $warna = trim($_POST['warna'][$i]);
        if ($merek === '' || $warna === '') {
            throw new AturanException("Lengkapi merek dan warna pasang ke-$nomor.");
        }
        if (empty($_POST['utama'][$i])) {
            throw new AturanException("Pilih satu layanan utama. Periksa layanan pasang ke-$nomor.");
        }

        jalankan('INSERT INTO detail (pesanan_id, merek, model, warna, ukuran, catatan) VALUES (?, ?, ?, ?, ?, ?)',
            [$id, $merek, kosongJadiNull($_POST['model'][$i]), $warna,
             kosongJadiNull($_POST['ukuran'][$i]), kosongJadiNull($_POST['catatan'][$i])]);
        $detailId = $db->lastInsertId();

        simpanPaket($detailId, 'AWAL', $i);
        $jumlahFoto = simpanFoto($i, $detailId, 'PENGAJUAN', $akun['id']);
        if ($jumlahFoto < 1 || $jumlahFoto > 3) {
            throw new AturanException("Pilih 1 sampai 3 foto untuk pasang ke-$nomor.");
        }
    }

    ubahStatus($id, 'MENUNGGU_VERIFIKASI', $akun['id']);
    $db->commit();
} catch (Throwable $e) {
    gagal($e, 'reservasi.jsp');
}
kembali('pesanan.jsp', "Reservasi diterima dengan nomor $id. Kami periksa fotonya dulu, ya.");
