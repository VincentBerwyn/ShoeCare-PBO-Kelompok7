-- Struktur database ShoeCare

CREATE DATABASE IF NOT EXISTS shoecare
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE shoecare;

-- Akun pelanggan dan admin
CREATE TABLE pengguna (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nama        VARCHAR(100) NOT NULL,
    wa          VARCHAR(20)  NOT NULL UNIQUE,
    email       VARCHAR(150) NOT NULL UNIQUE,
    sandi_hash  VARCHAR(255) NOT NULL,
    peran       VARCHAR(12)  NOT NULL DEFAULT 'PELANGGAN',
    kunci_sesi  CHAR(64)     NULL UNIQUE
) ENGINE=InnoDB;

-- Katalog layanan
CREATE TABLE layanan (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nama        VARCHAR(100) NOT NULL,
    kategori    VARCHAR(12)  NOT NULL,
    deskripsi   TEXT         NOT NULL,
    tarif       BIGINT       NOT NULL CHECK (tarif >= 0),
    hari        INT          NOT NULL CHECK (hari >= 0),
    aktif       TINYINT(1)   NOT NULL DEFAULT 1,
    gambar      VARCHAR(100) NOT NULL DEFAULT 'ikon.svg',  -- berkas di assets/images
    area        VARCHAR(255) NULL,                         -- bagian sepatu yang dirawat
    proses      TEXT         NULL                          -- satu langkah per baris
) ENGINE=InnoDB;

-- Induk reservasi
CREATE TABLE pesanan (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    pelanggan_id    INT          NOT NULL,
    dibuat          DATETIME     NOT NULL,
    tanggal         DATE         NOT NULL,
    status          VARCHAR(32)  NOT NULL,
    final_pada      DATETIME     NULL,
    total           BIGINT       NULL,
    kode            VARCHAR(32)  NULL UNIQUE,
    diterima        DATETIME     NULL,
    estimasi        DATE         NULL,
    catatan_proses  TEXT         NULL,
    FOREIGN KEY (pelanggan_id) REFERENCES pengguna(id) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=101;

-- Satu baris = satu pasang sepatu
CREATE TABLE detail (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    pesanan_id  INT          NOT NULL,
    merek       VARCHAR(80)  NOT NULL,
    model       VARCHAR(100) NULL,
    warna       VARCHAR(60)  NOT NULL,
    ukuran      VARCHAR(15)  NULL,
    catatan     TEXT         NULL,
    kondisi     TEXT         NULL,
    FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=201;

-- Paket layanan AWAL dan USULAN beserta salinan harga
CREATE TABLE pilihan (
    detail_id   INT          NOT NULL,
    layanan_id  INT          NOT NULL,
    paket       VARCHAR(8)   NOT NULL,
    nama        VARCHAR(100) NOT NULL,
    kategori    VARCHAR(12)  NOT NULL,
    tarif       BIGINT       NOT NULL CHECK (tarif >= 0),
    hari        INT          NOT NULL CHECK (hari >= 0),
    PRIMARY KEY (detail_id, layanan_id, paket),
    FOREIGN KEY (detail_id)  REFERENCES detail(id)  ON DELETE RESTRICT,
    FOREIGN KEY (layanan_id) REFERENCES layanan(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Satu hasil pemeriksaan per pasang
CREATE TABLE verifikasi (
    detail_id   INT          NOT NULL PRIMARY KEY,
    admin_id    INT          NOT NULL,
    bahan       VARCHAR(80)  NOT NULL,
    hasil       VARCHAR(16)  NOT NULL,
    alasan      TEXT         NULL,
    pilihan     VARCHAR(8)   NULL,
    waktu       DATETIME     NOT NULL,
    FOREIGN KEY (detail_id) REFERENCES detail(id)   ON DELETE RESTRICT,
    FOREIGN KEY (admin_id)  REFERENCES pengguna(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Satu baris = satu percobaan QR
CREATE TABLE pembayaran (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    pesanan_id  INT          NOT NULL,
    token       CHAR(32)     NOT NULL UNIQUE,
    nominal     BIGINT       NOT NULL CHECK (nominal >= 0),
    status      VARCHAR(16)  NOT NULL,
    dibuat      DATETIME     NOT NULL,
    berakhir    DATETIME     NOT NULL,
    lunas       DATETIME     NULL,
    FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=301;

-- Rujukan berkas foto
CREATE TABLE foto (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    detail_id     INT          NOT NULL,
    pengunggah_id INT          NOT NULL,
    jenis         VARCHAR(12)  NOT NULL,
    lokasi        VARCHAR(255) NOT NULL,
    waktu         DATETIME     NOT NULL,
    FOREIGN KEY (detail_id)     REFERENCES detail(id)   ON DELETE RESTRICT,
    FOREIGN KEY (pengunggah_id) REFERENCES pengguna(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Riwayat perubahan status
CREATE TABLE riwayat (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    pesanan_id  INT          NOT NULL,
    status      VARCHAR(32)  NOT NULL,
    waktu       DATETIME     NOT NULL,
    pelaku_id   INT          NULL,
    FOREIGN KEY (pesanan_id) REFERENCES pesanan(id)  ON DELETE RESTRICT,
    FOREIGN KEY (pelaku_id)  REFERENCES pengguna(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Akun khusus Java: hanya boleh membaca (SELECT). Penulisan data lewat PHP.
CREATE USER IF NOT EXISTS 'shoecare_baca'@'localhost' IDENTIFIED BY 'baca123';
GRANT SELECT ON shoecare.* TO 'shoecare_baca'@'localhost';
CREATE USER IF NOT EXISTS 'shoecare_baca'@'127.0.0.1' IDENTIFIED BY 'baca123';
GRANT SELECT ON shoecare.* TO 'shoecare_baca'@'127.0.0.1';
