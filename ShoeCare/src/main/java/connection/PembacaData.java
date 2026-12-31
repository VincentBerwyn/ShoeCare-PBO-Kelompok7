package connection;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import model.*;

public class PembacaData {
    private JDBC db = new JDBC();

    // ---------- Pengguna ----------

    // Mencari akun yang sedang login dari kunci di cookie.
    public Pengguna penggunaDariKunci(String kunci) throws SQLException {
        return cariPengguna("SELECT * FROM pengguna WHERE kunci_sesi=?", kunci);
    }

    public Pengguna pengguna(int id) throws SQLException {
        return cariPengguna("SELECT * FROM pengguna WHERE id=?", id);
    }

    private Pengguna cariPengguna(String query, Object nilai) throws SQLException {
        Pengguna hasil = null;
        try {
            db.connect();
            ResultSet rs = db.getData(query, nilai);
            if (rs.next()) {
                int id = rs.getInt("id");
                String nama = rs.getString("nama");
                String email = rs.getString("email");
                String wa = rs.getString("wa");

                if (rs.getString("peran").equals("ADMIN")) {
                    hasil = new Admin(id, nama, email, wa);
                } else {
                    hasil = new Pelanggan(id, nama, email, wa);
                }
            }
        } finally {
            db.disconnect();
        }
        return hasil;
    }

    // ---------- Layanan ----------

    public List<Layanan> semuaLayanan() throws SQLException {
        return bacaLayanan("SELECT * FROM layanan ORDER BY id");
    }

    public List<Layanan> layananAktif() throws SQLException {
        return bacaLayanan("SELECT * FROM layanan WHERE aktif=1 ORDER BY id");
    }

    private List<Layanan> bacaLayanan(String query) throws SQLException {
        List<Layanan> daftar = new ArrayList<>();
        try {
            db.connect();
            ResultSet rs = db.getData(query);
            while (rs.next()) {
                daftar.add(new Layanan(rs.getInt("id"), rs.getString("nama"),
                        rs.getString("kategori"), rs.getString("deskripsi"),
                        rs.getLong("tarif"), rs.getInt("hari"), rs.getBoolean("aktif"),
                        rs.getString("gambar"), rs.getString("area"), rs.getString("proses")));
            }
        } finally {
            db.disconnect();
        }
        Collections.sort(daftar);
        return daftar;
    }

    public Layanan layanan(int id) throws SQLException {
        for (Layanan l : semuaLayanan()) {
            if (l.getId() == id) {
                return l;
            }
        }
        return null;
    }

    // ---------- Pesanan ----------

    public Pesanan pesanan(int id) throws SQLException, PesananTidakDitemukanException {
        return satuPesanan("SELECT * FROM pesanan WHERE id=?", id);
    }

    public Pesanan pesananDariKode(String kode) throws SQLException, PesananTidakDitemukanException {
        return satuPesanan("SELECT * FROM pesanan WHERE kode=?", kode);
    }

    public Pesanan pesananDariToken(String token) throws SQLException, PesananTidakDitemukanException {
        return satuPesanan("SELECT pesanan.* FROM pesanan JOIN pembayaran ON pembayaran.pesanan_id=pesanan.id"
                + " WHERE pembayaran.token=?", token);
    }

    private Pesanan satuPesanan(String query, Object nilai) throws SQLException, PesananTidakDitemukanException {
        List<Pesanan> daftar = new ArrayList<>();
        try {
            db.connect();
            daftar = bacaPesanan(db.getData(query, nilai));
        } finally {
            db.disconnect();
        }
        if (daftar.isEmpty()) {
            throw new PesananTidakDitemukanException(nilai.toString());
        }
        return daftar.get(0);
    }

    public List<Pesanan> pesananPelanggan(int pelangganId) throws SQLException {
        try {
            db.connect();
            return bacaPesanan(db.getData("SELECT * FROM pesanan WHERE pelanggan_id=? ORDER BY id DESC", pelangganId));
        } finally {
            db.disconnect();
        }
    }

    public List<Pesanan> semuaPesanan() throws SQLException {
        try {
            db.connect();
            return bacaPesanan(db.getData("SELECT * FROM pesanan ORDER BY id DESC"));
        } finally {
            db.disconnect();
        }
    }

    private List<Pesanan> bacaPesanan(ResultSet rs) throws SQLException {
        List<Pesanan> daftar = new ArrayList<>();
        while (rs.next()) {
            int id = rs.getInt("id");
            LocalDateTime finalPada = rs.getObject("final_pada", LocalDateTime.class);
            LocalDateTime diterima = rs.getObject("diterima", LocalDateTime.class);
            List<Pembayaran> pembayaran = bacaPembayaran(id);
            List<RiwayatStatus> riwayat = bacaRiwayat(id);

            ProsesLaundry proses = null;
            if (diterima != null) {
                proses = new ProsesLaundry(id, diterima,
                        rs.getObject("estimasi", LocalDate.class), rs.getString("catatan_proses"));
            }

            // Tenggat yang sudah lewat langsung terlihat walaupun PHP belum menyimpannya.
            String status = rs.getString("status");
            LocalDateTime kini = Pengaturan.kini();
            if (status.equals(Pesanan.MENUNGGU_PEMBAYARAN)) {
                LocalDateTime batas = finalPada.plusHours(24);
                if (!kini.isBefore(batas)) {
                    status = Pesanan.KEDALUWARSA;
                    riwayat.add(new RiwayatStatus(0, id, status, batas, null));
                }
            } else if (status.equals(Pesanan.MENUNGGU_PENYERAHAN) && diterima == null) {
                LocalDateTime batas = batasSerah(pembayaran);
                if (kini.isAfter(batas)) {
                    status = Pesanan.HANGUS;
                    riwayat.add(new RiwayatStatus(0, id, status, batas, null));
                }
            }

            daftar.add(new Pesanan(id, rs.getInt("pelanggan_id"), status,
                    rs.getObject("tanggal", LocalDate.class), rs.getString("kode"),
                    bacaDetail(id, null), rs.getObject("dibuat", LocalDateTime.class),
                    finalPada, rs.getObject("total", Long.class), riwayat, proses, pembayaran));
        }
        return daftar;
    }

    private LocalDateTime batasSerah(List<Pembayaran> pembayaran) {
        LocalDateTime batas = null;
        for (Pembayaran b : pembayaran) {
            if (b.isLunas()) {
                batas = b.batasSerah();
            }
        }
        return batas;
    }

    // ---------- Isi pesanan ----------

    public List<DetailPesanan> usulan(int pesananId) throws SQLException {
        try {
            db.connect();
            return bacaDetail(pesananId, Verifikasi.USULAN);
        } finally {
            db.disconnect();
        }
    }

    // Jika paket null, dipakai paket yang disepakati, atau AWAL jika belum ada keputusan.
    private List<DetailPesanan> bacaDetail(int pesananId, String paket) throws SQLException {
        List<DetailPesanan> daftar = new ArrayList<>();
        ResultSet rs = db.getData("SELECT * FROM detail WHERE pesanan_id=? ORDER BY id", pesananId);
        while (rs.next()) {
            int id = rs.getInt("id");
            Verifikasi verifikasi = bacaVerifikasi(id);

            String dipakai = paket;
            if (dipakai == null) {
                dipakai = Verifikasi.AWAL;
                if (verifikasi != null && verifikasi.paketFinal() != null) {
                    dipakai = verifikasi.paketFinal();
                }
            }

            Layanan utama = null;
            List<Layanan> tambahan = new ArrayList<>();
            ResultSet rsPilihan = db.getData("SELECT * FROM pilihan WHERE detail_id=? ORDER BY layanan_id", id);
            while (rsPilihan.next()) {
                if (rsPilihan.getString("paket").equals(dipakai)) {
                    Layanan l = new Layanan(rsPilihan.getInt("layanan_id"), rsPilihan.getString("nama"),
                            rsPilihan.getString("kategori"), "",
                            rsPilihan.getLong("tarif"), rsPilihan.getInt("hari"), true);
                    if (l.isUtama()) {
                        utama = l;
                    } else {
                        tambahan.add(l);
                    }
                }
            }

            // utama null berarti pasang ini tidak punya paket USULAN.
            if (utama != null) {
                Sepatu sepatu = new Sepatu(rs.getString("merek"), rs.getString("model"),
                        rs.getString("warna"), rs.getString("ukuran"));
                daftar.add(new DetailPesanan(id, sepatu, rs.getString("catatan"), utama, tambahan,
                        bacaFoto(id), rs.getString("kondisi"), verifikasi));
            }
        }
        return daftar;
    }

    private Verifikasi bacaVerifikasi(int detailId) throws SQLException {
        ResultSet rs = db.getData("SELECT * FROM verifikasi WHERE detail_id=?", detailId);
        if (rs.next()) {
            return new Verifikasi(detailId, rs.getInt("admin_id"), rs.getString("bahan"),
                    rs.getString("hasil"), rs.getString("alasan"), rs.getString("pilihan"),
                    rs.getObject("waktu", LocalDateTime.class));
        }
        return null;
    }

    private List<DokumentasiFoto> bacaFoto(int detailId) throws SQLException {
        List<DokumentasiFoto> daftar = new ArrayList<>();
        ResultSet rs = db.getData("SELECT * FROM foto WHERE detail_id=? ORDER BY id", detailId);
        while (rs.next()) {
            daftar.add(new DokumentasiFoto(rs.getInt("id"), detailId, rs.getString("jenis"),
                    rs.getString("lokasi"), rs.getObject("waktu", LocalDateTime.class),
                    rs.getInt("pengunggah_id")));
        }
        return daftar;
    }

    private List<Pembayaran> bacaPembayaran(int pesananId) throws SQLException {
        List<Pembayaran> daftar = new ArrayList<>();
        ResultSet rs = db.getData("SELECT * FROM pembayaran WHERE pesanan_id=? ORDER BY id", pesananId);
        while (rs.next()) {
            daftar.add(new Pembayaran(rs.getInt("id"), pesananId, rs.getLong("nominal"),
                    rs.getString("status"), rs.getObject("berakhir", LocalDateTime.class),
                    rs.getObject("lunas", LocalDateTime.class), rs.getString("token"),
                    rs.getObject("dibuat", LocalDateTime.class)));
        }
        return daftar;
    }

    private List<RiwayatStatus> bacaRiwayat(int pesananId) throws SQLException {
        List<RiwayatStatus> daftar = new ArrayList<>();
        ResultSet rs = db.getData("SELECT * FROM riwayat WHERE pesanan_id=? ORDER BY waktu, id", pesananId);
        while (rs.next()) {
            daftar.add(new RiwayatStatus(rs.getInt("id"), pesananId, rs.getString("status"),
                    rs.getObject("waktu", LocalDateTime.class), rs.getObject("pelaku_id", Integer.class)));
        }
        return daftar;
    }
}
