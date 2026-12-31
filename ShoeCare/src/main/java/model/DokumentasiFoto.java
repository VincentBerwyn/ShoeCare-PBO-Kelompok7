package model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class DokumentasiFoto {
    public static final String PENGAJUAN = "PENGAJUAN";
    public static final String BEFORE = "BEFORE";
    public static final String AFTER = "AFTER";

    private int id;
    private int detailId;
    private String jenis;
    private String lokasi;
    private LocalDateTime waktu;
    private int pengunggahId;

    public DokumentasiFoto(int id, int detailId, String jenis, String lokasi,
            LocalDateTime waktu, int pengunggahId) {
        this.id = id;
        this.detailId = detailId;
        this.jenis = jenis;
        this.lokasi = lokasi;
        this.waktu = waktu;
        this.pengunggahId = pengunggahId;
    }

    public boolean sesuai(String jenisCari) {
        return jenis.equals(jenisCari);
    }

    public String keterangan() {
        return jenis + " / " + waktu.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));
    }

    public int getId() {
        return id;
    }

    public int getDetailId() {
        return detailId;
    }

    public String getJenis() {
        return jenis;
    }

    public String getLokasi() {
        return lokasi;
    }

    public LocalDateTime getWaktu() {
        return waktu;
    }

    public int getPengunggahId() {
        return pengunggahId;
    }
}
