<?php
// F07 Penerimaan: catat waktu serah, lalu simpan foto sebelum perawatan.
require_once 'sesi.php';
require_once 'status.php';
$admin = wajibLogin('ADMIN');
$id = (int) isian('pesanan_id');
$halaman = 'admin/terima.jsp?kode=' . $id;

try {
    perbaruiTenggat($id);
    $db->beginTransaction();
    $pesanan = ambilPesanan($id, 'MENUNGGU_PENYERAHAN');

    // ---------- Langkah 1: catat waktu serah ----------
    if (isian('aksi') === 'serah') {
        if ($pesanan['diterima'] !== null) {
            throw new AturanException('Waktu serah sudah dicatat.');
        }
        if (isian('lengkap') !== '1') {
            throw new AturanException('Semua pasangan harus diserahkan. Penerimaan sebagian tidak tersedia.');
        }
        if (date('H:i') < JAM_BUKA || date('H:i') > JAM_TUTUP) {
            throw new AturanException('Penerimaan hanya pada jam buka ' . JAM_BUKA . ' sampai ' . JAM_TUTUP . '.');
        }
        jalankan('UPDATE pesanan SET diterima=? WHERE id=?', [kini(), $id]);
        $db->commit();
        kembali($halaman, 'Waktu serah tercatat. Lengkapi foto awal setiap pasangan.');
    }

    // ---------- Langkah 2: simpan foto BEFORE dan kondisi ----------
    if ($pesanan['diterima'] === null) {
        throw new AturanException('Catat waktu serah terlebih dahulu.');
    }
    foreach (daftarDetail($id) as $d) {
        jalankan('UPDATE detail SET kondisi=? WHERE id=?', [kosongJadiNull($_POST['kondisi'][$d['id']] ?? ''), $d['id']]);
        simpanFoto($d['id'], $d['id'], 'BEFORE', $admin['id']);
    }

    // Foto yang sudah masuk tetap disimpan walaupun pasang lain belum lengkap.
    $kurang = pasangTanpaFoto($id, 'BEFORE');
    if ($kurang !== '') {
        $db->commit();
        kembali($halaman, "Data belum lengkap. Foto awal pasang $kurang belum ada.", 'gagal');
    }

    // Semua pasang dikerjakan bersamaan, jadi estimasi memakai durasi paling lama.
    $terlama = 0;
    foreach (rincianFinal($id) as $r) {
        $terlama = max($terlama, $r['hari']);
    }
    $estimasi = date('Y-m-d', strtotime($pesanan['diterima'] . " +$terlama days"));
    jalankan('UPDATE pesanan SET estimasi=? WHERE id=?', [$estimasi, $id]);
    ubahStatus($id, 'DALAM_ANTREAN', $admin['id']);
    $db->commit();
} catch (Throwable $e) {
    gagal($e, $halaman);
}
kembali('admin/proses.jsp?id=' . $id, 'Pesanan masuk antrean.');
