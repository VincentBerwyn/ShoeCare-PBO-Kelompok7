<?php
// F02 Katalog: tambah, ubah, nonaktifkan, dan aktifkan layanan.
require_once 'sesi.php';
wajibLogin('ADMIN');

$aksi = isian('aksi');
$id   = (int) isian('id');

if ($aksi === 'nonaktif') {
    jalankan('UPDATE layanan SET aktif=0 WHERE id=?', [$id]);
    kembali('admin/layanan.jsp', 'Layanan dinonaktifkan.');
}
if ($aksi === 'aktif') {
    jalankan('UPDATE layanan SET aktif=1 WHERE id=?', [$id]);
    kembali('admin/layanan.jsp', 'Layanan diaktifkan.');
}

if ($aksi === 'simpan') {
    $nama      = isian('nama');
    $kategori  = isian('kategori');
    $deskripsi = isian('deskripsi');
    $tarif     = (int) isian('tarif');
    $hari      = (int) isian('hari');
    $area      = kosongJadiNull(isian('area'));
    $proses    = kosongJadiNull(isian('proses'));

    $halaman = 'admin/layanan.jsp?tambah=1';
    if ($id > 0) {
        $halaman = 'admin/layanan.jsp?id=' . $id;
    }
    if ($nama === '' || $deskripsi === '' || ($kategori !== 'UTAMA' && $kategori !== 'TAMBAHAN')) {
        kembali($halaman, 'Lengkapi nama, kategori, dan deskripsi.', 'gagal');
    }
    if ($tarif < 0 || $hari < 0 || ($kategori === 'UTAMA' && $hari < 1)) {
        kembali($halaman, 'Periksa tarif atau durasi. Layanan utama minimal 1 hari.', 'gagal');
    }

    if ($id > 0) {
        jalankan('UPDATE layanan SET nama=?, kategori=?, deskripsi=?, tarif=?, hari=?, area=?, proses=? WHERE id=?',
            [$nama, $kategori, $deskripsi, $tarif, $hari, $area, $proses, $id]);
    } else {
        jalankan('INSERT INTO layanan (nama, kategori, deskripsi, tarif, hari, area, proses) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$nama, $kategori, $deskripsi, $tarif, $hari, $area, $proses]);
    }
    kembali('admin/layanan.jsp', 'Layanan tersimpan.');
}
kembali('admin/layanan.jsp');
