package model;

import java.util.List;

public abstract class Pengguna {
    private int id;
    private String nama;
    private String email;
    private String wa;

    protected Pengguna(int id, String nama, String email, String wa) {
        this.id = id;
        this.nama = nama;
        this.email = email;
        this.wa = wa;
    }

    public abstract List<String> tampilkanMenu();

    public int getId() {
        return id;
    }

    public String getNama() {
        return nama;
    }

    public String getEmail() {
        return email;
    }

    public String getWa() {
        return wa;
    }
}
