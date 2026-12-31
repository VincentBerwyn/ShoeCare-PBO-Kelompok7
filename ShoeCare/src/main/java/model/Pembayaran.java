package model;

import java.time.LocalDateTime;

public class Pembayaran {
    public static final String MENUNGGU = "MENUNGGU";
    public static final String GAGAL = "GAGAL";
    public static final String DIBATALKAN = "DIBATALKAN";
    public static final String KEDALUWARSA = "KEDALUWARSA";
    public static final String LUNAS = "LUNAS";

    private int id;
    private int pesananId;
    private long nominal;
    private String status;
    private LocalDateTime berakhir;
    private LocalDateTime lunasPada;
    private String token;
    private LocalDateTime dibuat;

    public Pembayaran(int id, int pesananId, long nominal, String status,
            LocalDateTime berakhir, LocalDateTime lunasPada,
            String token, LocalDateTime dibuat) {
        this.id = id;
        this.pesananId = pesananId;
        this.nominal = nominal;
        this.status = status;
        this.berakhir = berakhir;
        this.lunasPada = lunasPada;
        this.token = token;
        this.dibuat = dibuat;
    }

    // QR masih bisa dipakai jika belum dibayar dan waktunya belum habis.
    public boolean aktif(LocalDateTime kini) {
        return status.equals(MENUNGGU) && kini.isBefore(berakhir);
    }

    public boolean isLunas() {
        return status.equals(LUNAS);
    }

    // Sepatu harus diserahkan paling lambat 24 jam setelah lunas.
    public LocalDateTime batasSerah() {
        if (!isLunas()) {
            return null;
        }
        return lunasPada.plusHours(24);
    }

    public String labelNominal() {
        return "Rp" + String.format("%,d", nominal).replace(',', '.');
    }

    public int getId() {
        return id;
    }

    public int getPesananId() {
        return pesananId;
    }

    public long getNominal() {
        return nominal;
    }

    public String getStatus() {
        return status;
    }

    public LocalDateTime getBerakhir() {
        return berakhir;
    }

    public LocalDateTime getLunasPada() {
        return lunasPada;
    }

    public String getToken() {
        return token;
    }

    public LocalDateTime getDibuat() {
        return dibuat;
    }
}
