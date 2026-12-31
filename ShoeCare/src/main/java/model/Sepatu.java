package model;

public class Sepatu {
    private String merek;
    private String model;
    private String warna;
    private String ukuran;

    public Sepatu(String merek, String model, String warna, String ukuran) {
        this.merek = merek;
        this.model = model;
        this.warna = warna;
        this.ukuran = ukuran;
    }

    public String label() {
        if (model == null) {
            return merek + " " + warna;
        }
        return merek + " " + model + " " + warna;
    }

    public String deskripsi() {
        if (ukuran == null) {
            return label();
        }
        return label() + " (" + ukuran + ")";
    }

    public String getMerek() {
        return merek;
    }

    public String getModel() {
        return model;
    }

    public String getWarna() {
        return warna;
    }

    public String getUkuran() {
        return ukuran;
    }
}
