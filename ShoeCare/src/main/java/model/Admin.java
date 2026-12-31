package model;

import java.util.ArrayList;
import java.util.List;

public class Admin extends Pengguna {

    public Admin(int id, String nama, String email, String wa) {
        super(id, nama, email, wa);
    }

    @Override
    public List<String> tampilkanMenu() {
        List<String> menu = new ArrayList<>();
        menu.add("Beranda");
        menu.add("Pesanan");
        menu.add("Reservasi");
        menu.add("Pengerjaan");
        menu.add("Transaksi");
        menu.add("Layanan");
        return menu;
    }

    public boolean bolehVerifikasi(Pesanan p) {
        return p.getStatus().equals(Pesanan.MENUNGGU_VERIFIKASI);
    }

    public boolean bolehTerima(Pesanan p) {
        return p.getStatus().equals(Pesanan.MENUNGGU_PENYERAHAN) && p.sudahLunas();
    }

    public boolean bolehSerahkan(Pesanan p) {
        return p.getStatus().equals(Pesanan.SIAP_DIAMBIL) && p.sudahLunas();
    }
}
