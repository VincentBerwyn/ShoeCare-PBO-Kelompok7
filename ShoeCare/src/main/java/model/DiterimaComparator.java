package model;

import java.util.Comparator;

public class DiterimaComparator implements Comparator<Pesanan> {

    @Override
    public int compare(Pesanan p1, Pesanan p2) {
        return p1.getProses().getDiterima().compareTo(p2.getProses().getDiterima());
    }
}
