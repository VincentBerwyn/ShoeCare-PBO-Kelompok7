<?php
// Koneksi MySQL dan fungsi yang dipakai semua file PHP.
require_once 'pengaturan.php';

try {
    $db = new PDO('mysql:host=127.0.0.1;dbname=' . DB_NAMA . ';charset=utf8mb4', DB_USER, DB_SANDI);
    $db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $db->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    exit('Database tidak dapat dihubungi.');
}

class AturanException extends Exception
{
}

// Menjalankan perintah SQL. Tanda tanya (?) diisi dari $isi supaya aman dari SQL injection.
function jalankan($sql, $isi = [])
{
    global $db;
    $perintah = $db->prepare($sql);
    $perintah->execute($isi);
    return $perintah;
}

function kini()
{
    return date('Y-m-d H:i:s');
}

// Mengambil isian form tanpa spasi di awal dan akhir.
function isian($nama)
{
    return trim($_POST[$nama] ?? '');
}

// Isian yang boleh kosong disimpan sebagai NULL.
function kosongJadiNull($teks)
{
    $teks = trim($teks);
    if ($teks === '') {
        return null;
    }
    return $teks;
}

// Kembali ke halaman Java sambil menitipkan pesan lewat cookie.
function kembali($halaman, $pesan = '', $jenis = 'ok')
{
    if ($pesan !== '') {
        setcookie('SCPESAN', $jenis . '|' . $pesan, 0, '/');
    }
    header('Location: ' . URL_JAVA . $halaman, true, 303);
    exit;
}

// Dipanggil di dalam catch: batalkan semua perubahan, lalu kembali dengan pesan.
function gagal($e, $halaman)
{
    global $db;
    if ($db->inTransaction()) {
        $db->rollBack();
    }
    hapusFotoBaru();

    if ($e instanceof AturanException) {
        kembali($halaman, $e->getMessage(), 'gagal');
    }
    error_log($e);
    kembali($halaman, 'Data gagal disimpan. Silakan coba lagi.', 'gagal');
}

// ---------- Unggah foto ----------

$fotoBaru = [];   // foto yang dihapus lagi jika prosesnya gagal

function hapusFotoBaru()
{
    global $fotoBaru;
    foreach ($fotoBaru as $file) {
        unlink($file);
    }
    $fotoBaru = [];
}

// Menyimpan foto dari input foto[$indeks][]. Mengembalikan jumlah foto yang tersimpan.
function simpanFoto($indeks, $detailId, $jenis, $akunId)
{
    global $fotoBaru;
    $jumlah = 0;
    $daftar = $_FILES['foto']['tmp_name'][$indeks] ?? [];

    foreach ($daftar as $n => $sementara) {
        $galat = $_FILES['foto']['error'][$indeks][$n];
        if ($galat === UPLOAD_ERR_NO_FILE) {
            continue;
        }
        if ($galat !== UPLOAD_ERR_OK || filesize($sementara) > 5 * 1024 * 1024) {
            throw new AturanException('Foto gagal dimuat. Ukuran maksimal 5 MB.');
        }

        // Periksa isi filenya, bukan hanya nama filenya.
        $tipe = mime_content_type($sementara);
        if ($tipe !== 'image/jpeg' && $tipe !== 'image/png' && $tipe !== 'image/webp') {
            throw new AturanException('Foto harus berupa JPG, PNG, atau WebP.');
        }

        // Nama file dibuat acak supaya tidak saling menimpa.
        $namaFile = $detailId . '-' . $jenis . '-' . bin2hex(random_bytes(8)) . '.' . substr($tipe, 6);
        if (!is_dir(FOLDER_FOTO)) {
            mkdir(FOLDER_FOTO, 0777, true);
        }
        move_uploaded_file($sementara, FOLDER_FOTO . $namaFile);
        $fotoBaru[] = FOLDER_FOTO . $namaFile;

        jalankan('INSERT INTO foto (detail_id, pengunggah_id, jenis, lokasi, waktu) VALUES (?, ?, ?, ?, ?)',
            [$detailId, $akunId, $jenis, $namaFile, kini()]);
        $jumlah++;
    }
    return $jumlah;
}
