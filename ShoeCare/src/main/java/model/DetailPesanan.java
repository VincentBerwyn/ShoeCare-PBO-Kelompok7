package model;

import java.util.List;

public class DetailPesanan implements Biaya {
    private int id;
    private Sepatu sepatu;
    private String catatan;
    private Layanan utama;
    private List<Layanan> tambahan;
    private List<DokumentasiFoto> foto;
    private String kondisi;
    private Verifikasi verifikasi;

    public DetailPesanan(int id, Sepatu sepatu, String catatan, Layanan utama,
            List<Layanan> tambahan, List<DokumentasiFoto> foto,
            String kondisi, Verifikasi verifikasi) {
        this.id = id;
        this.sepatu = sepatu;
        this.catatan = catatan;
        this.utama = utama;
        this.tambahan = tambahan;
        this.foto = foto;
        this.kondisi = kondisi;
        this.verifikasi = verifikasi;
    }

    @Override
    public long subtotal() {
        long total = utama.subtotal();
        for (Layanan l : tambahan) {
            total += l.subtotal();
        }
        return total;
    }

    @Override
    public int durasi() {
        int hari = utama.durasi();
        for (Layanan l : tambahan) {
            hari += l.durasi();
        }
        return hari;
    }

    public boolean adaFoto(String jenis) {
        for (DokumentasiFoto f : foto) {
            if (f.sesuai(jenis)) {
                return true;
            }
        }
        return false;
    }

    public String labelSepatu() {
        return sepatu.label();
    }

    public boolean perluPersetujuan() {
        return verifikasi != null && verifikasi.perluKeputusan();
    }

    public int getId() {
        return id;
    }

    public Sepatu getSepatu() {
        return sepatu;
    }

    public String getCatatan() {
        return catatan;
    }

    public Layanan getUtama() {
        return utama;
    }

    public List<Layanan> getTambahan() {
        return tambahan;
    }

    public List<DokumentasiFoto> getFoto() {
        return foto;
    }

    public String getKondisi() {
        return kondisi;
    }

    public Verifikasi getVerifikasi() {
        return verifikasi;
    }
}
