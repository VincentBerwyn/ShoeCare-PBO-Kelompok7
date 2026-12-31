<?php
// F04 Verifikasi: admin menilai semua pasang dalam satu pesanan.
require_once 'sesi.php';
require_once 'status.php';
$admin = wajibLogin('ADMIN');
$id = (int) isian('pesanan_id');

try {
    $db->beginTransaction();
    ambilPesanan($id, 'MENUNGGU_VERIFIKASI');
    $adaUsulan = false;

    foreach (daftarDetail($id) as $n => $d) {
        $nomor    = $n + 1;
        $detailId = $d['id'];
        $bahan    = trim($_POST['bahan'][$detailId] ?? '');
        $hasil    = $_POST['hasil'][$detailId] ?? '';
        $alasan   = trim($_POST['alasan'][$detailId] ?? '');
        $pilihan  = 'AWAL';

        if ($bahan === '' || !in_array($hasil, ['SESUAI', 'SARAN', 'TIDAK_LAYAK'])) {
            throw new AturanException("Lengkapi penilaian pasangan ke-$nomor.");
        }

        if ($hasil !== 'SESUAI') {
            if ($alasan === '' || empty($_POST['utama'][$detailId])) {
                throw new AturanException("Isi alasan dan layanan usulan pasangan ke-$nomor.");
            }
            simpanPaket($detailId, 'USULAN', $detailId);

            // Usulan harus berbeda dari pilihan awal.
            $sql = 'SELECT GROUP_CONCAT(layanan_id ORDER BY layanan_id) FROM pilihan WHERE detail_id=? AND paket=?';
            $awal   = jalankan($sql, [$detailId, 'AWAL'])->fetchColumn();
            $usulan = jalankan($sql, [$detailId, 'USULAN'])->fetchColumn();
            if ($awal === $usulan) {
                throw new AturanException("Usulan pasangan ke-$nomor masih sama dengan pilihan awal.");
            }
            $pilihan = null;   // menunggu keputusan pelanggan
            $adaUsulan = true;
        }

        jalankan('INSERT INTO verifikasi (detail_id, admin_id, bahan, hasil, alasan, pilihan, waktu) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$detailId, $admin['id'], $bahan, $hasil, kosongJadiNull($alasan), $pilihan, kini()]);
    }

    if ($adaUsulan) {
        ubahStatus($id, 'MENUNGGU_PERSETUJUAN', $admin['id']);
        $pesan = 'Hasil terkirim. Menunggu keputusan pelanggan.';
    } else {
        finalisasi($id, $admin['id']);
        $pesan = 'Hasil terkirim. Pelanggan dapat langsung membayar.';
    }
    $db->commit();
} catch (Throwable $e) {
    gagal($e, 'admin/verifikasi.jsp?id=' . $id);
}
kembali('DashboardServlet', $pesan);
