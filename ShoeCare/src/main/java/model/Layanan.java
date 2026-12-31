package model;

import java.util.ArrayList;
import java.util.List;

public class Layanan implements Biaya, Comparable<Layanan> {
    public static final String UTAMA = "UTAMA";
    public static final String TAMBAHAN = "TAMBAHAN";

    private int id;
    private String nama;
    private String kategori;
    private String deskripsi;
    private long tarif;
    private int hari;
    private boolean aktif;
    private String gambar;
    private String area;
    private String proses;

    public Layanan(int id, String nama, String kategori, String deskripsi,
            long tarif, int hari, boolean aktif) {
        this.id = id;
        this.nama = nama;
        this.kategori = kategori;
        this.deskripsi = deskripsi;
        this.tarif = tarif;
        this.hari = hari;
        this.aktif = aktif;
    }

    public Layanan(int id, String nama, String kategori, String deskripsi,
            long tarif, int hari, boolean aktif, String gambar, String area, String proses) {
        this(id, nama, kategori, deskripsi, tarif, hari, aktif);
        this.gambar = gambar;
        this.area = area;
        this.proses = proses;
    }

    public boolean isUtama() {
        return kategori.equals(UTAMA);
    }

    public String label() {
        return nama + " - Rp" + String.format("%,d", tarif).replace(',', '.');
    }

    // Kalimat pertama deskripsi, untuk kartu di katalog.
    public String ringkasan() {
        int titik = deskripsi.indexOf(". ");
        if (titik == -1) {
            return deskripsi;
        }
        return deskripsi.substring(0, titik + 1);
    }

    // Di database, setiap langkah ditulis pada baris sendiri.
    public List<String> daftarProses() {
        List<String> hasil = new ArrayList<>();
        if (proses != null) {
            for (String langkah : proses.split("\n")) {
                if (!langkah.trim().isEmpty()) {
                    hasil.add(langkah.trim());
                }
            }
        }
        return hasil;
    }

    @Override
    public long subtotal() {
        return tarif;
    }

    @Override
    public int durasi() {
        return hari;
    }

    @Override
    public int compareTo(Layanan lain) {
        return Long.compare(this.tarif, lain.tarif);
    }

    public int getId() {
        return id;
    }

    public String getNama() {
        return nama;
    }

    public String getKategori() {
        return kategori;
    }

    public String getDeskripsi() {
        return deskripsi;
    }

    public long getTarif() {
        return tarif;
    }

    public int getHari() {
        return hari;
    }

    public boolean isAktif() {
        return aktif;
    }

    public String getGambar() {
        return gambar;
    }

    public String getArea() {
        return area;
    }

    public String getProses() {
        return proses;
    }
}
