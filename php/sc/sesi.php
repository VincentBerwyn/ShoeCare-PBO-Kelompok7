<?php
// Login bersama PHP dan Java. Kunci acak disimpan di cookie SCSESI dan di tabel pengguna.
require_once 'koneksi.php';

function mulaiSesi($id)
{
    $kunci = bin2hex(random_bytes(32));
    jalankan('UPDATE pengguna SET kunci_sesi=? WHERE id=?', [$kunci, $id]);
    setcookie('SCSESI', $kunci, ['path' => '/', 'httponly' => true, 'samesite' => 'Lax']);
}

function akhiriSesi()
{
    jalankan('UPDATE pengguna SET kunci_sesi=NULL WHERE kunci_sesi=?', [$_COOKIE['SCSESI'] ?? '']);
    setcookie('SCSESI', '', time() - 3600, '/');
}

// Mengambil akun yang sedang login. Hasilnya false jika belum login.
function akunAktif()
{
    return jalankan('SELECT * FROM pengguna WHERE kunci_sesi=?', [$_COOKIE['SCSESI'] ?? ''])->fetch();
}

// Memastikan yang membuka file ini sudah login dengan peran yang benar.
function wajibLogin($peran)
{
    $akun = akunAktif();
    if (!$akun) {
        kembali('LoginServlet?logout=login', 'Silakan masuk terlebih dahulu.', 'gagal');
    }
    if ($akun['peran'] !== $peran) {
        kembali('login.jsp', 'Akun ini tidak boleh melakukan tindakan tersebut.', 'gagal');
    }
    return $akun;
}
