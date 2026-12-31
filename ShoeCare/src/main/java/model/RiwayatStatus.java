package model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class RiwayatStatus {
    private int id;
    private int pesananId;
    private String status;
    private LocalDateTime waktu;
    private Integer pelakuId;

    public RiwayatStatus(int id, int pesananId, String status, LocalDateTime waktu, Integer pelakuId) {
        this.id = id;
        this.pesananId = pesananId;
        this.status = status;
        this.waktu = waktu;
        this.pelakuId = pelakuId;
    }

    public String labelStatus() {
        return status.replace('_', ' ');
    }

    public String waktuTampil() {
        return waktu.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));
    }

    public boolean olehSistem() {
        return pelakuId == null;
    }

    public int getId() {
        return id;
    }

    public int getPesananId() {
        return pesananId;
    }

    public String getStatus() {
        return status;
    }

    public LocalDateTime getWaktu() {
        return waktu;
    }

    public Integer getPelakuId() {
        return pelakuId;
    }
}
