package model;

import java.util.ArrayList;
import java.util.List;

public class Pelanggan extends Pengguna {

    public Pelanggan(int id, String nama, String email, String wa) {
        super(id, nama, email, wa);
    }

    @Override
    public List<String> tampilkanMenu() {
        List<String> menu = new ArrayList<>();
        menu.add("Beranda");
        menu.add("Layanan");
        menu.add("Pesanan Saya");
        menu.add("Profil");
        return menu;
    }

    public boolean milikSaya(Pesanan p) {
        return p.getPelangganId() == getId();
    }

    public boolean bolehMenanggapi(Pesanan p) {
        return milikSaya(p) && p.getStatus().equals(Pesanan.MENUNGGU_PERSETUJUAN);
    }

    public boolean bolehBayar(Pesanan p) {
        return milikSaya(p) && p.getStatus().equals(Pesanan.MENUNGGU_PEMBAYARAN);
    }
}
