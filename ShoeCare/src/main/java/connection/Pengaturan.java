package connection;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;

// Pengaturan aplikasi Java.
public class Pengaturan {
    public static final String DB_URL = "jdbc:mysql://localhost:3306/shoecare?useSSL=false&allowPublicKeyRetrieval=true";
    public static final String DB_USER = "shoecare_baca";
    public static final String DB_SANDI = "baca123";

    public static final String URL_PHP = "http://localhost/sc/";

    public static final LocalTime JAM_BUKA = LocalTime.of(9, 0);
    public static final LocalTime JAM_TUTUP = LocalTime.of(20, 0);
    public static final String ALAMAT = "Tanyakan lokasi penyerahan ke ShoeMin via WhatsApp";
    public static final String NAMA_KONTAK = "ShoeMin";
    public static final String WA = "6285330260809";
    public static final String WA_TAMPIL = "+62 853-3026-0809";

    public static LocalDateTime kini() {
        return LocalDateTime.now(ZoneId.of("Asia/Jakarta")).withNano(0);
    }

    // Tanggal bisa dipilih jika toko masih sempat buka dalam 24 jam setelah pembayaran.
    public static boolean tanggalTersedia(LocalDate tanggal, LocalDateTime lunas) {
        LocalDateTime mulai = tanggal.atTime(JAM_BUKA);
        LocalDateTime akhir = tanggal.atTime(JAM_TUTUP);
        LocalDateTime batas = lunas.plusHours(24);

        if (lunas.isAfter(mulai)) {
            mulai = lunas;
        }
        if (batas.isBefore(akhir)) {
            akhir = batas;
        }
        return mulai.isBefore(akhir);
    }

    // Yang mungkin masuk 24 jam hanya hari ini dan besok.
    public static List<LocalDate> pilihanTanggal() {
        List<LocalDate> hasil = new ArrayList<>();
        LocalDate hariIni = kini().toLocalDate();
        LocalDate besok = hariIni.plusDays(1);

        if (tanggalTersedia(hariIni, kini())) {
            hasil.add(hariIni);
        }
        if (tanggalTersedia(besok, kini())) {
            hasil.add(besok);
        }
        return hasil;
    }
}
