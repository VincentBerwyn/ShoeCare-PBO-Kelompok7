<?php
// F01 Akun: daftar, masuk, ubah profil, dan keluar.
require_once 'sesi.php';

$aksi  = isian('aksi');
$nama  = isian('nama');
$wa    = str_replace(' ', '', isian('wa'));
$email = strtolower(isian('email'));
$sandi = $_POST['sandi'] ?? '';
$tuju  = urlencode(isian('tuju'));   // halaman yang dibuka setelah login

// ---------- Keluar ----------
if ($aksi === 'keluar') {
    akhiriSesi();
    kembali('LoginServlet?logout=ya', 'Kamu sudah keluar.');
}

// ---------- Masuk ----------
if ($aksi === 'masuk') {
    $akun = jalankan('SELECT * FROM pengguna WHERE email=?', [$email])->fetch();
    if (!$akun || !password_verify($sandi, $akun['sandi_hash'])) {
        kembali('login.jsp?tuju=' . $tuju, 'Email atau kata sandi salah.', 'gagal');
    }
    mulaiSesi($akun['id']);
    kembali('LoginServlet?tuju=' . $tuju, 'Berhasil masuk.');
}

// ---------- Daftar dan ubah profil ----------
$halaman = 'login.jsp?daftar=1&tuju=' . $tuju;
if ($aksi === 'profil') {
    $akun = wajibLogin('PELANGGAN');
    $halaman = 'profil.jsp?ubah=1';
}

$sandiWajib = $aksi === 'daftar' || $sandi !== '';   // di profil, sandi boleh dikosongkan
if ($nama === '') {
    kembali($halaman, 'Nama wajib diisi.', 'gagal');
}
if (!preg_match('/^\+?[0-9]{9,15}$/', $wa)) {
    kembali($halaman, 'Nomor WhatsApp harus berisi 9 sampai 15 angka.', 'gagal');
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    kembali($halaman, 'Format email belum benar.', 'gagal');
}
if ($sandiWajib && strlen($sandi) < 8) {
    kembali($halaman, 'Kata sandi minimal 8 karakter.', 'gagal');
}
if ($sandi !== ($_POST['konfirmasi'] ?? '')) {
    kembali($halaman, 'Konfirmasi tidak sama.', 'gagal');
}

// Email dan nomor WhatsApp tidak boleh sama dengan akun lain.
$idSaya = $akun['id'] ?? 0;
$ganda = jalankan('SELECT id FROM pengguna WHERE (email=? OR wa=?) AND id<>?', [$email, $wa, $idSaya])->fetch();
if ($ganda) {
    kembali($halaman, 'Email atau nomor sudah digunakan.', 'gagal');
}

if ($aksi === 'daftar') {
    jalankan("INSERT INTO pengguna (nama, wa, email, sandi_hash, peran) VALUES (?, ?, ?, ?, 'PELANGGAN')",
        [$nama, $wa, $email, password_hash($sandi, PASSWORD_DEFAULT)]);
    kembali('login.jsp?tuju=' . $tuju, 'Akun berhasil dibuat. Silakan masuk.');
}

if ($aksi === 'profil') {
    jalankan('UPDATE pengguna SET nama=?, wa=?, email=? WHERE id=?', [$nama, $wa, $email, $idSaya]);
    if ($sandi !== '') {
        jalankan('UPDATE pengguna SET sandi_hash=? WHERE id=?', [password_hash($sandi, PASSWORD_DEFAULT), $idSaya]);
    }
    // Lewat LoginServlet supaya nama di session Java ikut diperbarui.
    kembali('LoginServlet', 'Profil tersimpan.');
}
