package model;

public class PesananTidakDitemukanException extends Exception {
    private String dicari;

    public PesananTidakDitemukanException(String dicari) {
        super("Pesanan tidak ditemukan");
        this.dicari = dicari;
    }

    public String getDicari() {
        return dicari;
    }
}
