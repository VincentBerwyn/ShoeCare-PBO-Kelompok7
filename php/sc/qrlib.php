<?php
// Pembentuk gambar QR tanpa internet, sesuai standar QR versi 5 (37 x 37 kotak).

/** Mengubah teks menjadi matriks QR berisi true (hitam) dan false (putih). */
function matriksQr(string $teks): array
{
    $n = 37;
    $data = koreksiGalat(dataQr($teks));
    $m = array_fill(0, $n, array_fill(0, $n, false));   // warna kotak
    $f = $m;                                            // kotak pola tetap
    $isi = function (int $x, int $y, bool $hitam) use (&$m, &$f, $n) {
        if ($x >= 0 && $x < $n && $y >= 0 && $y < $n) {
            $m[$y][$x] = $hitam;
            $f[$y][$x] = true;
        }
    };

    // Garis waktu
    for ($i = 0; $i < $n; $i++) {
        $isi(6, $i, $i % 2 === 0);
        $isi($i, 6, $i % 2 === 0);
    }
    // Tiga penanda sudut beserta garis pemisahnya
    foreach ([[3, 3], [$n - 4, 3], [3, $n - 4]] as [$cx, $cy]) {
        for ($dy = -4; $dy <= 4; $dy++) {
            for ($dx = -4; $dx <= 4; $dx++) {
                $jarak = max(abs($dx), abs($dy));
                $isi($cx + $dx, $cy + $dy, $jarak !== 2 && $jarak !== 4);
            }
        }
    }
    // Satu penanda penyelaras untuk versi 5
    for ($dy = -2; $dy <= 2; $dy++) {
        for ($dx = -2; $dx <= 2; $dx++) {
            $isi(30 + $dx, 30 + $dy, max(abs($dx), abs($dy)) !== 1);
        }
    }
    // Informasi format: koreksi L (01) dan pola masker 0 (000)
    $format = 1 << 3;
    $sisa = $format;
    for ($i = 0; $i < 10; $i++) {
        $sisa = ($sisa << 1) ^ (($sisa >> 9) * 0x537);
    }
    $bit = (($format << 10) | $sisa) ^ 0x5412;
    $b = fn(int $i): bool => (($bit >> $i) & 1) === 1;
    for ($i = 0; $i <= 5; $i++) {
        $isi(8, $i, $b($i));
    }
    $isi(8, 7, $b(6));
    $isi(8, 8, $b(7));
    $isi(7, 8, $b(8));
    for ($i = 9; $i < 15; $i++) {
        $isi(14 - $i, 8, $b($i));
    }
    for ($i = 0; $i < 8; $i++) {
        $isi($n - 1 - $i, 8, $b($i));
    }
    for ($i = 8; $i < 15; $i++) {
        $isi(8, $n - 15 + $i, $b($i));
    }
    $isi(8, $n - 8, true);

    // Isi data zig-zag dari kanan bawah, sekaligus menerapkan masker 0
    $ke = 0;
    $jumlahBit = count($data) * 8;
    for ($kanan = $n - 1; $kanan >= 1; $kanan -= 2) {
        if ($kanan === 6) {
            $kanan = 5;
        }
        for ($v = 0; $v < $n; $v++) {
            for ($j = 0; $j < 2; $j++) {
                $x = $kanan - $j;
                $y = (($kanan + 1) & 2) === 0 ? $n - 1 - $v : $v;
                if ($f[$y][$x]) {
                    continue;
                }
                $hitam = $ke < $jumlahBit && (($data[$ke >> 3] >> (7 - ($ke & 7))) & 1) === 1;
                $ke++;
                $m[$y][$x] = $hitam !== (($x + $y) % 2 === 0);
            }
        }
    }
    return $m;
}

/** Menyusun 108 byte data: mode byte, panjang, isi, lalu pengisi. */
function dataQr(string $teks): array
{
    $panjang = strlen($teks);
    if ($panjang > 106) {
        throw new InvalidArgumentException('Alamat QR terlalu panjang.');
    }
    $bit = '0100' . sprintf('%08b', $panjang);
    foreach (str_split($teks) as $huruf) {
        $bit .= sprintf('%08b', ord($huruf));
    }
    $bit .= '0000';
    $data = array_map('bindec', str_split($bit, 8));
    for ($isi = 0xEC; count($data) < 108; $isi ^= 0xEC ^ 0x11) {
        $data[] = $isi;
    }
    return $data;
}

/** Menambahkan 26 byte koreksi galat Reed-Solomon. */
function koreksiGalat(array $data): array
{
    $kali = function (int $a, int $b): int {
        $z = 0;
        for ($i = 7; $i >= 0; $i--) {
            $z = ($z << 1) ^ (($z >> 7) * 0x11D);
            $z ^= (($b >> $i) & 1) * $a;
        }
        return $z;
    };
    $derajat = 26;
    $pembagi = array_fill(0, $derajat, 0);
    $pembagi[$derajat - 1] = 1;
    $akar = 1;
    for ($i = 0; $i < $derajat; $i++) {
        for ($j = 0; $j < $derajat; $j++) {
            $pembagi[$j] = $kali($pembagi[$j], $akar);
            if ($j + 1 < $derajat) {
                $pembagi[$j] ^= $pembagi[$j + 1];
            }
        }
        $akar = $kali($akar, 2);
    }
    $sisa = array_fill(0, $derajat, 0);
    foreach ($data as $byte) {
        $faktor = $byte ^ array_shift($sisa);
        $sisa[] = 0;
        foreach ($pembagi as $i => $p) {
            $sisa[$i] ^= $kali($p, $faktor);
        }
    }
    return array_merge($data, $sisa);
}

/** Menggambar matriks sebagai SVG dengan tepi putih 4 kotak. */
function svgQr(string $teks): string
{
    $jalur = '';
    foreach (matriksQr($teks) as $y => $baris) {
        foreach ($baris as $x => $hitam) {
            if ($hitam) {
                $jalur .= 'M' . ($x + 4) . ' ' . ($y + 4) . 'h1v1h-1z';
            }
        }
    }
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 45 45" width="450" height="450" shape-rendering="crispEdges">'
        . '<rect width="45" height="45" fill="#fff"/><path fill="#000" d="' . $jalur . '"/></svg>';
}
