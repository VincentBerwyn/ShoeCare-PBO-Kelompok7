<?php
// F05 Pembayaran: ganti tanggal, buat QR, bayar, atau batalkan.
require_once 'sesi.php';
require_once 'status.php';
$akun = wajibLogin('PELANGGAN');
$aksi = isian('aksi');
$id   = (int) isian('pesanan_id');

// Tombol Bayar dan Batalkan mengirim token dari QR, bukan nomor pesanan.
$token = isian('token');
if ($token !== '') {
    $id = (int) jalankan('SELECT pesanan_id FROM pembayaran WHERE token=?', [$token])->fetchColumn();
}

// Pesanan harus milik akun ini.
$milikSaya = jalankan('SELECT id FROM pesanan WHERE id=? AND pelanggan_id=?', [$id, $akun['id']])->fetch();
if (!$milikSaya) {
    kembali('pesanan.jsp', 'Transaksi tidak ditemukan.', 'gagal');
}
$halaman = 'bayar.jsp?id=' . $id;

try {
    perbaruiTenggat($id);
    $db->beginTransaction();
    $pesanan = ambilPesanan($id, 'MENUNGGU_PEMBAYARAN');

    // ---------- Ganti tanggal penyerahan ----------
    if ($aksi === 'tanggal') {
        if (!tanggalTersedia(isian('tanggal'), kini())) {
            throw new AturanException('Pilih tanggal yang masih tersedia.');
        }
        jalankan('UPDATE pesanan SET tanggal=? WHERE id=?', [isian('tanggal'), $id]);
        $db->commit();
        kembali($halaman, 'Tanggal penyerahan diperbarui.');
    }

    // ---------- Batalkan percobaan ----------
    if ($aksi === 'batal') {
        jalankan("UPDATE pembayaran SET status='DIBATALKAN' WHERE token=? AND status='MENUNGGU'", [$token]);
        $db->commit();
        kembali($halaman, 'Percobaan pembayaran dibatalkan.');
    }

    if (!tanggalTersedia($pesanan['tanggal'], kini())) {
        throw new AturanException('Tanggal penyerahan sudah lewat. Pilih tanggal baru sebelum membayar.');
    }

    // ---------- Buat QR ----------
    if ($aksi === 'qr') {
        $aktif = jalankan("SELECT id FROM pembayaran WHERE pesanan_id=? AND status='MENUNGGU'", [$id])->fetch();
        if (!$aktif) {
            // QR berlaku 15 menit, tetapi tidak boleh melewati batas tagihan.
            $berakhir = min(date('Y-m-d H:i:s', strtotime('+15 minutes')), tambah24Jam($pesanan['final_pada']));
            jalankan("INSERT INTO pembayaran (pesanan_id, token, nominal, status, dibuat, berakhir) VALUES (?, ?, ?, 'MENUNGGU', ?, ?)",
                [$id, bin2hex(random_bytes(16)), $pesanan['total'], kini(), $berakhir]);
        }
        $db->commit();
        kembali($halaman, 'QR tersedia.');
    }

    // ---------- Bayar ----------
    if ($aksi === 'bayar') {
        $aktif = jalankan("SELECT id FROM pembayaran WHERE token=? AND status='MENUNGGU'", [$token])->fetch();
        if (!$aktif) {
            throw new AturanException('Waktu habis atau percobaan sudah ditutup. Buat QR baru.');
        }
        if (UJI_GAGAL) {
            jalankan("UPDATE pembayaran SET status='GAGAL' WHERE token=?", [$token]);
            $db->commit();
            kembali($halaman, 'Pembayaran gagal. Silakan coba lagi.', 'gagal');
        }
        jalankan("UPDATE pembayaran SET status='LUNAS', lunas=? WHERE token=?", [kini(), $token]);
        jalankan('UPDATE pesanan SET kode=? WHERE id=?', ['SC-' . $id, $id]);
        ubahStatus($id, 'MENUNGGU_PENYERAHAN', null);
        $db->commit();
        kembali('nota.jsp?id=' . $id, 'Pembayaran berhasil.');
    }

    throw new AturanException('Tindakan tidak dikenal.');
} catch (Throwable $e) {
    gagal($e, $halaman);
}
