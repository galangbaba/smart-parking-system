import 'dart:io';
// KAD 8: enumiration
enum JenisKendaraan { MOBIL, MOTOR}
// KAD 6: ABSTRAK CLASS & KAD 3: ENCAPSULATION
abstract class Kendaraan {
  // variabel di awali '_' mengidentifikasi private properti di dart
  final String _nomorPlat;
  final JenisKendaraan _jenis;
  final DateTime _waktuMasuk;

  //konstruktor utama (kad 1 & 2)
  Kendaraan(this._nomorPlat, this._jenis) : _waktuMasuk = DateTime.now();

  // Getter untuk mengakses properti privat keluar class
  String get nomorPlat => _nomorPlat;
  JenisKendaraan get jenis => _jenis;
  DateTime get waktuMasuk => _waktuMasuk;

  // abstract method (harus diimplementasikan di subclass)
  int hitungTarif(DateTime waktuKeluar);
}

// Kad 4: inheritance (Turunan dari kendaraan)
class Mobil extends Kendaraan {
  //construktor memanggil super construktor (parent)
  Mobil(String nomorPlat) : super(nomorPlat, JenisKendaraan.MOBIL);

  // KAD 5: POLIMORPHISM (Overriding method)
  @override
  int hitungTarif(DateTime waktuKeluar) {
    // menghitung durasi detik (sebagai simulasi jam dunia nyata)
    int durasiDetik = waktuKeluar.difference(waktuMasuk).inSeconds;
    if (durasiDetik <= 0) durasiDetik = 1;
    return durasiDetik * 5000; // tarif mobil: Rp.5000 / detik (jam)
  }
}

class Motor extends Kendaraan {
    Motor(String nomorPlat) : super(nomorPlat, JenisKendaraan.MOTOR);

    // KAD 5: POLIMORPHISM (Overriding method)
    @override
    int hitungTarif(DateTime waktuKeluar) {
      int durasiDetik = waktuKeluar.difference(waktuMasuk).inSeconds;
      if (durasiDetik <= 0) durasiDetik = 1;
      return durasiDetik * 2000;
    }
}

// MANAGEMENT CLASS (SISTEM STRUKTUR DATA & LOGIK)
class GedungParkir {
  // KAD 10: GENERIC COLECTION
  // List bertindak sebagai Stack (LIFO) menggunakan properti '.add' dan 'removeLast'
  final List<Kendaraan> _lantai1 = [];
  final List<Kendaraan> _lantai2 = [];
  final int _kapasitasPerLantai = 3;

  // Map untuk mencari posisi kendaraan secara cepat instan 0(1)
  final Map<String, String> _petaLokasi = {};

  bool kendaraanMasuk(Kendaraan k) {
    // Cari Slot kosong dari lantai 1 dahulu
    if (_lantai1.length < _kapasitasPerLantai) {
      _lantai1.add(k); // Push ke stack lantai 1
      _petaLokasi[k.nomorPlat] = "Lantai 1, Posisi Ke-${_lantai1.length}";
      return true;
    }
    // Jika lantai 1 penuh, arahkan ke lantai 2
    else if (_lantai2.length < _kapasitasPerLantai) {
      _lantai2.add(k);
      _petaLokasi[k.nomorPlat] = "Lantai 2, Posisi Ke-${_lantai2.length}";
      return true;
    }
    return false; // semualantai penuh
  }

  void kendaraanKeluar(String platNomor) {
    if (!_petaLokasi.containsKey(platNomor)) {
      print("!!Kendaraan Dengan plat $platNomor tidak ditemukan di gedung!!");
      return;
    }

    String lokasi = _petaLokasi[platNomor]!;
    List<Kendaraan> lantaiTarget = lokasi.contains("Lantai 1") ? _lantai1 : _lantai2;
    List<Kendaraan> temporaryHold = []; // stack sementara untuk memindahkan penghalang

    Kendaraan? kendaraanTarget;

    // Logika LIFO (LAST IN, FIRST OUT)
    // Keluarkan kendaraan paling depan/atas sampai menemukan plat nomor target
    while (lantaiTarget.isNotEmpty) {
      Kendaraan top = lantaiTarget.removeLast(); //pop dari stack utama
      if (top.nomorPlat == platNomor) {
        kendaraanTarget = top;
        break;
      } else {
        print("Memindahkan sementara kendaraan ${top.nomorPlat} agar target bisa keluar.");
        temporaryHold.add(top); // masukan ke stack sementara
      }
    }

    // Proses pembayaran dan cetak struk jika target di temukan
    if (kendaraanTarget != null) {
      DateTime waktuKeluar = DateTime.now();
      int totalBiaya = kendaraanTarget.hitungTarif(waktuKeluar);

      print("\n=============================");
      print(" STRUKTUR PEMBAYARAN PARKIR ");
      print("============================");
      print("Nomor Plat   : ${kendaraanTarget.nomorPlat}");
      print("Jenis        : ${kendaraanTarget.jenis.toString().split('.').last}");
      print("Total Biaya  : Rp.$totalBiaya");
      print("=============================\n");

      _petaLokasi.remove(platNomor);
    }

    //kembalikan kendaraan penghalang ke dalam list/stack semula
    while (temporaryHold.isNotEmpty) {
      Kendaraan balikan = temporaryHold.removeLast();
      lantaiTarget.add(balikan);

      //mengatur ulang peta lokasi karena posisinya maju/bergeser
      String lt = (lantaiTarget == _lantai1) ? "Lantai 1" : "Lantai 2";
      _petaLokasi[balikan.nomorPlat] = "$lt, posisi ke-${lantaiTarget.length}";
    }
  }

  void cariKendaraan(String platNomor) {
    if (_petaLokasi.containsKey(platNomor)) {
      print("Kendaraan $platNomor di temukan di: ${_petaLokasi[platNomor]}");
    } else {
      print("!!Kendaraan Tidak di temukan di dalam system!!");
    }
  }

  void tampilkanStatusGedung() {
    print("\n======  STATUS GEDUNG PARKIR   ======");
    _cetakVisualLantai("Lantai 2", _lantai2);
    _cetakVisualLantai("Lantai 1", _lantai1);
    print("=====================================\n");
  }

  void _cetakVisualLantai(String namaLantai, List<Kendaraan> lantai) {
    stdout.write("[$namaLantai] ");
    for (int i = 0; i < _kapasitasPerLantai; i++) {
      if (i < lantai.length) {
        stdout.write("[ ${lantai[i].nomorPlat} ] ");
      } else {
        stdout.write("[ Kosong ] ");
      }
    }
    print(" < Pintu");
  }
}

// ========================================
// MAIN FUNCTION & RUNNER INTERACTION
// ========================================
void main() {
  GedungParkir mallParkir = GedungParkir();

  while (true) {
    mallParkir.tampilkanStatusGedung();
    print("\nMENU UTAMA:");
    print("1. Kendaraan Masuk (Parkir)");
    print("2. Kendaraan Keluar (Bayar)");
    print("3. Cari Posisi Kendaraan");
    print("4. Keluar Aplikasi");
    stdout.write("Pilihan Anda: ");

    String? inputMenu = stdin.readLineSync();

    switch (inputMenu) {
      case '1':
      stdout.write("Masukan Nomor Plat (Contoh: B1234ABC): ");
      String platMasuk = stdin.readLineSync()!.toUpperCase().replaceAll(' ', '');

      print("Pilih Jenis Kendaraan:");
      print("1. Mobil");
      print("2. Motor");
      stdout.write("Pilihan: ");
      String? inputJenis = stdin.readLineSync();

      Kendaraan kendaraanBaru;
      if (inputJenis == '2') {
        kendaraanBaru = Motor(platMasuk);
      } else {
        kendaraanBaru = Mobil(platMasuk); //default mobil
      }

      if (mallParkir.kendaraanMasuk(kendaraanBaru)) {
        print("Kendaraan Berhasil Masuk Dan Mendapatkan Slot");
      } else {
        print("!!Gagal Masuk, Parkiran penuh (Lantai 1 & 2 Penuh)!!");
      }
      break;

      case '2':
        stdout.write("Masuk Nomor Plat kendaraan yang akan keluar: ");
        String platKeluar = stdin.readLineSync()!.toUpperCase().replaceAll(' ', '');
        mallParkir.kendaraanKeluar(platKeluar);
        break;

      case '3':
        stdout.write("Masuk Nomor Plat kendaraan yang di cari: ");
        String platCari = stdin.readLineSync()!.toUpperCase().replaceAll(' ', '');
        mallParkir.cariKendaraan(platCari);
        break;

      case '4':
        print("Terima kasih telah menggunakan Smart Parking System!");
        exit(0);

      default:
        print("!! Pilihan Menu Tidak Tersedia!!");
    }

    print("\nTekan [ENTER] untuk melanjutkan......");
    stdin.readLineSync();
  }
}