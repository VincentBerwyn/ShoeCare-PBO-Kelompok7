package model;

import java.time.LocalDateTime;

public class Verifikasi {
    public static final String SESUAI = "SESUAI";
    public static final String SARAN = "SARAN";
    public static final String TIDAK_LAYAK = "TIDAK_LAYAK";
    public static final String AWAL = "AWAL";
    public static final String USULAN = "USULAN";

    private int detailId;
    private int adminId;
    private String bahan;
    private String hasil;
    private String alasan;
    private String pilihan;
    private LocalDateTime waktu;

    public Verifikasi(int detailId, int adminId, String bahan, String hasil,
            String alasan, String pilihan, LocalDateTime waktu) {
        this.detailId = detailId;
        this.adminId = adminId;
        this.bahan = bahan;
        this.hasil = hasil;
        this.alasan = alasan;
        this.pilihan = pilihan;
        this.waktu = waktu;
    }

    public boolean perluKeputusan() {
        return !hasil.equals(SESUAI) && pilihan == null;
    }

    public boolean bolehAwal() {
        return !hasil.equals(TIDAK_LAYAK);
    }

    public long selisih(long awal, long usulan) {
        return usulan - awal;
    }

    public String paketFinal() {
        if (hasil.equals(SESUAI)) {
            return AWAL;
        }
        return pilihan;
    }

    public int getDetailId() {
        return detailId;
    }

    public int getAdminId() {
        return adminId;
    }

    public String getBahan() {
        return bahan;
    }

    public String getHasil() {
        return hasil;
    }

    public String getAlasan() {
        return alasan;
    }

    public String getPilihan() {
        return pilihan;
    }

    public LocalDateTime getWaktu() {
        return waktu;
    }
}
