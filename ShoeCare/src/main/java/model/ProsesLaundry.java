package model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public class ProsesLaundry {
    private int pesananId;
    private LocalDateTime diterima;
    private LocalDate estimasi;
    private String catatan;

    public ProsesLaundry(int pesananId, LocalDateTime diterima, LocalDate estimasi, String catatan) {
        this.pesananId = pesananId;
        this.diterima = diterima;
        this.estimasi = estimasi;
        this.catatan = catatan;
    }

    // Semua pasang dikerjakan bersamaan, jadi dipakai durasi yang paling lama.
    public LocalDate estimasiAwal(List<DetailPesanan> items) {
        int terlama = 0;
        for (DetailPesanan d : items) {
            if (d.durasi() > terlama) {
                terlama = d.durasi();
            }
        }
        return diterima.toLocalDate().plusDays(terlama);
    }

    public boolean fotoLengkap(List<DetailPesanan> items, String jenis) {
        for (DetailPesanan d : items) {
            if (!d.adaFoto(jenis)) {
                return false;
            }
        }
        return true;
    }

    public boolean siapDiambil(List<DetailPesanan> items) {
        return fotoLengkap(items, DokumentasiFoto.BEFORE) && fotoLengkap(items, DokumentasiFoto.AFTER);
    }

    public String estimasiTampil() {
        if (estimasi == null) {
            return "Belum ditetapkan";
        }
        if (catatan == null) {
            return estimasi.toString();
        }
        return estimasi + " - " + catatan;
    }

    public int getPesananId() {
        return pesananId;
    }

    public LocalDateTime getDiterima() {
        return diterima;
    }

    public LocalDate getEstimasi() {
        return estimasi;
    }

    public String getCatatan() {
        return catatan;
    }
}
