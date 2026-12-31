package connection;

import java.net.URLDecoder;
import java.net.URLEncoder;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.*;

public class Tampilan {
    private static final Locale INDONESIA = new Locale("id", "ID");

    // ---------- Format teks ----------

    // Mengubah tanda khusus HTML supaya teks dari pengguna tidak dibaca sebagai kode.
    public static String aman(String teks) {
        if (teks == null) {
            return "";
        }
        return teks.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    public static String rupiah(long nilai) {
        return "Rp" + String.format("%,d", nilai).replace(',', '.');
    }

    public static String waktu(LocalDate tanggal) {
        if (tanggal == null) {
            return "Belum ada";
        }
        return tanggal.format(DateTimeFormatter.ofPattern("d MMM yyyy", INDONESIA));
    }

    public static String waktu(LocalDateTime waktu) {
        if (waktu == null) {
            return "Belum ada";
        }
        return waktu.format(DateTimeFormatter.ofPattern("d MMM yyyy, HH.mm", INDONESIA));
    }

    // MENUNGGU_PEMBAYARAN menjadi Menunggu pembayaran
    public static String status(String nilai) {
        String teks = nilai.replace('_', ' ').toLowerCase();
        return teks.substring(0, 1).toUpperCase() + teks.substring(1);
    }

    public static String jamBuka() {
        return (Pengaturan.JAM_BUKA + "\u2013" + Pengaturan.JAM_TUTUP).replace(':', '.');
    }

    public static String durasi(Layanan l) {
        if (l.isUtama()) {
            return l.getHari() + " hari";
        }
        return "+" + l.getHari() + " hari";
    }

    public static String namaLayanan(DetailPesanan d) {
        String nama = d.getUtama().getNama();
        for (Layanan l : d.getTambahan()) {
            nama += " + " + l.getNama();
        }
        return nama;
    }

    public static int angka(String teks) {
        try {
            return Integer.parseInt(teks);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    // ---------- Daftar ----------

    public static List<Pesanan> menurutStatus(List<Pesanan> daftar, String status) {
        return daftar.stream()
                .filter(p -> p.getStatus().equals(status))
                .collect(Collectors.toList());
    }

    public static Pembayaran percobaanAktif(Pesanan p) {
        for (Pembayaran b : p.getPembayaran()) {
            if (b.aktif(Pengaturan.kini())) {
                return b;
            }
        }
        return null;
    }

    // ---------- Potongan HTML ----------

    public static String tandaStatus(String status) {
        return "<span class=\"status " + status.toLowerCase() + "\">" + status(status) + "</span>";
    }

    public static String kosong(String teks) {
        return "<li class=\"kosong\">" + teks + "</li>";
    }

    public static String barisPesanan(Pesanan p, String tombol, String alamat) {
        String sepatu = "";
        for (DetailPesanan d : p.getDaftarDetail()) {
            if (!sepatu.isEmpty()) {
                sepatu += ", ";
            }
            sepatu += d.labelSepatu();
        }

        String keterangan = "Rencana serah " + waktu(p.getTanggal());
        if (p.getProses() != null && p.getProses().getEstimasi() != null) {
            keterangan = "Estimasi selesai " + waktu(p.getProses().getEstimasi());
        }

        String html = "<li><div><h3>" + p.judul() + "</h3>" + tandaStatus(p.getStatus()) + "</div>";
        html += "<div><p>" + aman(sepatu) + "</p><p class=\"lembut\">" + keterangan + "</p></div>";
        html += "<strong>" + rupiah(p.totalTampil()) + "</strong>";
        html += "<a class=\"tombol garis\" href=\"" + alamat + "\">" + tombol + "</a></li>";
        return html;
    }

    private static String barisLayanan(Layanan l) {
        return "<li><span>" + aman(l.getNama()) + " <small>" + status(l.getKategori()) + ", " + durasi(l)
                + "</small></span><span>" + rupiah(l.getTarif()) + "</span></li>";
    }

    public static String isiPasang(DetailPesanan d, int nomor) {
        String html = "<div class=\"baris\"><h3>" + nomor + ". " + aman(d.labelSepatu()) + "</h3>";
        html += "<strong>" + rupiah(d.subtotal()) + "</strong></div>";
        if (d.getSepatu().getUkuran() != null) {
            html += "<p class=\"lembut\">Ukuran " + aman(d.getSepatu().getUkuran()) + "</p>";
        }

        html += "<ul class=\"paket\">" + barisLayanan(d.getUtama());
        for (Layanan l : d.getTambahan()) {
            html += barisLayanan(l);
        }
        html += "</ul><p class=\"lembut\">Waktu perawatan " + d.durasi() + " hari</p>";

        if (d.getCatatan() != null) {
            html += "<p class=\"lembut\">Catatan: " + aman(d.getCatatan()) + "</p>";
        }
        if (d.getKondisi() != null) {
            html += "<p class=\"lembut\">Kondisi saat diterima: " + aman(d.getKondisi()) + "</p>";
        }
        return html;
    }

    // Foto satu jenis. Gambarnya dikirim oleh foto.php setelah memeriksa hak akses.
    public static String foto(DetailPesanan d, String jenis) {
        String nama = "Foto pengajuan";
        if (jenis.equals(DokumentasiFoto.BEFORE)) {
            nama = "Sebelum";
        } else if (jenis.equals(DokumentasiFoto.AFTER)) {
            nama = "Sesudah";
        }

        String html = "";
        for (DokumentasiFoto f : d.getFoto()) {
            if (f.sesuai(jenis)) {
                String alamat = Pengaturan.URL_PHP + "foto.php?id=" + f.getId();
                html += "<figure><a href=\"" + alamat + "\" target=\"_blank\">";
                html += "<img src=\"" + alamat + "\" alt=\"" + nama + " " + aman(d.labelSepatu()) + "\"></a>";
                html += "<figcaption>" + nama + "</figcaption></figure>";
            }
        }
        return html;
    }

    public static String semuaFoto(DetailPesanan d) {
        return "<div class=\"foto\">" + foto(d, DokumentasiFoto.PENGAJUAN)
                + foto(d, DokumentasiFoto.BEFORE) + foto(d, DokumentasiFoto.AFTER) + "</div>";
    }

    public static String linimasa(Pesanan p) {
        String html = "<ol class=\"linimasa\">";
        int nomor = 0;
        for (RiwayatStatus r : p.getRiwayat()) {
            nomor++;
            String kelas = "beres";
            if (nomor == p.getRiwayat().size() && !r.getStatus().equals(Pesanan.SELESAI)) {
                kelas = "berjalan";
                if (p.sudahBerakhir()) {
                    kelas = "gagal";
                }
            }

            html += "<li class=\"" + kelas + "\"><strong>" + status(r.getStatus()) + "</strong>";
            html += "<span>" + waktu(r.getWaktu());
            if (r.olehSistem()) {
                html += ", otomatis";
            } else if (r.getStatus().equals(Pesanan.DIBATALKAN)) {
                if (r.getPelakuId() == p.getPelangganId()) {
                    html += ", oleh pelanggan";
                } else {
                    html += ", oleh admin";
                }
            }
            html += "</span></li>";
        }
        return html + "</ol>";
    }

    public static String pilihanLayanan(List<Layanan> katalog, String kategori, String nama, List<Layanan> terpilih) {
        String jenis = "type=\"checkbox\"";
        if (kategori.equals(Layanan.UTAMA)) {
            jenis = "type=\"radio\" required";
        }

        String html = "";
        for (Layanan l : katalog) {
            if (l.getKategori().equals(kategori)) {
                String centang = "";
                for (Layanan t : terpilih) {
                    if (t.getId() == l.getId()) {
                        centang = " checked";
                    }
                }
                html += "<label class=\"pilihan\"><input " + jenis + " name=\"" + nama + "\" value=\"" + l.getId() + "\"";
                html += " data-nama=\"" + aman(l.getNama()) + "\" data-tarif=\"" + l.getTarif() + "\"";
                html += " data-hari=\"" + l.getHari() + "\"" + centang + ">";
                html += "<span>" + aman(l.getNama()) + " <small>" + durasi(l) + "</small></span>";
                html += "<span>" + rupiah(l.getTarif()) + "</span></label>";
            }
        }
        return html;
    }

    public static String kolomFoto(String nama, String teks, String fungsi) {
        return "<div class=\"kolom\"><label class=\"pilih-foto\">" + teks + " *"
                + "<input type=\"file\" name=\"" + nama + "\" accept=\"image/jpeg,image/png,image/webp\""
                + " required multiple onchange=\"" + fungsi + "(this)\">"
                + "<span class=\"tombol garis\">Pilih Foto</span></label>"
                + "<p class=\"galat\"></p><div class=\"foto\"></div></div>";
    }

    // ---------- Cookie dan pesan ----------

    public static String cookie(HttpServletRequest request, String nama) {
        if (request.getCookies() != null) {
            for (Cookie c : request.getCookies()) {
                if (c.getName().equals(nama)) {
                    return c.getValue();
                }
            }
        }
        return "";
    }

    // Menitipkan pesan untuk halaman berikutnya. Bentuknya "gagal|isi pesan", sama seperti di PHP.
    public static void titipPesan(HttpServletResponse response, String teks) throws java.io.IOException {
        Cookie c = new Cookie("SCPESAN", URLEncoder.encode("gagal|" + teks, "UTF-8"));
        c.setPath("/");
        response.addCookie(c);
    }

    // Mengambil pesan lalu menghapus cookie-nya, supaya hanya tampil satu kali.
    public static String ambilPesan(HttpServletRequest request, HttpServletResponse response) throws java.io.IOException {
        String pesan = cookie(request, "SCPESAN");
        Cookie hapus = new Cookie("SCPESAN", "");
        hapus.setPath("/");
        hapus.setMaxAge(0);
        response.addCookie(hapus);
        return URLDecoder.decode(pesan, "UTF-8");
    }
}
