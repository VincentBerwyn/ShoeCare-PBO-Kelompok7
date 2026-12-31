<?php
// Pengaturan backend PHP.
date_default_timezone_set('Asia/Jakarta');

const DB_NAMA  = 'shoecare';
const DB_USER  = 'root';
const DB_SANDI = '';

const URL_JAVA = 'http://localhost:8080/ShoeCare/';

const JAM_BUKA  = '09:00';
const JAM_TUTUP = '20:00';

const UJI_GAGAL = false;   // true = simulasi pembayaran gagal

// Foto disimpan di luar htdocs, yaitu C:\xampp\sc-data\foto
define('FOLDER_FOTO', dirname($_SERVER['DOCUMENT_ROOT']) . '/sc-data/foto/');
