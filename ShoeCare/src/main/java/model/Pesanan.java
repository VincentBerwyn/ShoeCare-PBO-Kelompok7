package model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public class Pesanan {
    public static final String MENUNGGU_VERIFIKASI = "MENUNGGU_VERIFIKASI";
    public static final String MENUNGGU_PERSETUJUAN = "MENUNGGU_PERSETUJUAN";
    public static final String MENUNGGU_PEMBAYARAN = "MENUNGGU_PEMBAYARAN";
    public static final String MENUNGGU_PENYERAHAN = "MENUNGGU_PENYERAHAN";
    public static final String DALAM_ANTREAN = "DALAM_ANTREAN";
    public static final String DIPROSES = "DIPROSES";
    public static final String SIAP_DIAMBIL = "SIAP_DIAMBIL";
    public static final String SELESAI = "SELESAI";
    public static final String KEDALUWARSA = "KEDALUWARSA";
    public static final String HANGUS = "HANGUS";
    public static final String DIBATALKAN = "DIBATALKAN";

    private int id;
    private int pelangganId;
    private String status;
    private LocalDate tanggal;
    private String kode;
    private List<DetailPesanan> daftarDetail;
    private LocalDateTime dibuat;
    private LocalDateTime finalPada;
    private Long totalFinal;
    private List<RiwayatStatus> riwayat;
    private ProsesLaundry proses;
    private List<Pembayaran> pembayaran;

    public Pesanan(int id, int pelangganId, String status, LocalDate tanggal, String kode,
            List<DetailPesanan> daftarDetail, LocalDateTime dibuat, LocalDateTime finalPada,
            Long totalFinal, List<RiwayatStatus> riwayat, ProsesLaundry proses,
            List<Pembayaran> pembayaran) {
        this.id = id;
        this.pelangganId = pelangganId;
        this.status = status;
        this.tanggal = tanggal;
        this.kode = kode;
        this.daftarDetail = daftarDetail;
        this.dibuat = dibuat;
        this.finalPada = finalPada;
        this.totalFinal = totalFinal;
        this.riwayat = riwayat;
        this.proses = proses;
        this.pembayaran = pembayaran;
    }

    public long totalTampil() {
        if (totalFinal != null) {
            return totalFinal;
        }
        long total = 0;
        for (DetailPesanan d : daftarDetail) {
            total += d.subtotal();
        }
        return total;
    }

    public boolean bolehMulai() {
        return status.equals(DALAM_ANTREAN);
    }

    public String judul() {
        if (kode == null) {
            return "Reservasi " + id;
        }
        return kode;
    }

    public Pembayaran pembayaranLunas() {
        for (Pembayaran b : pembayaran) {
            if (b.isLunas()) {
                return b;
            }
        }
        return null;
    }

    public boolean sudahLunas() {
        return pembayaranLunas() != null;
    }

    public boolean sudahBerakhir() {
        return status.equals(SELESAI) || status.equals(KEDALUWARSA)
                || status.equals(HANGUS) || status.equals(DIBATALKAN);
    }

    public boolean bolehDibatalkan() {
        return status.equals(MENUNGGU_VERIFIKASI) || status.equals(MENUNGGU_PERSETUJUAN)
                || status.equals(MENUNGGU_PEMBAYARAN);
    }

    public LocalDateTime batasBayar() {
        if (finalPada == null) {
            return null;
        }
        return finalPada.plusHours(24);
    }

    public int getId() {
        return id;
    }

    public int getPelangganId() {
        return pelangganId;
    }

    public String getStatus() {
        return status;
    }

    public LocalDate getTanggal() {
        return tanggal;
    }

    public String getKode() {
        return kode;
    }

    public List<DetailPesanan> getDaftarDetail() {
        return daftarDetail;
    }

    public LocalDateTime getDibuat() {
        return dibuat;
    }

    public LocalDateTime getFinalPada() {
        return finalPada;
    }

    public Long getTotalFinal() {
        return totalFinal;
    }

    public List<RiwayatStatus> getRiwayat() {
        return riwayat;
    }

    public ProsesLaundry getProses() {
        return proses;
    }

    public List<Pembayaran> getPembayaran() {
        return pembayaran;
    }
}
