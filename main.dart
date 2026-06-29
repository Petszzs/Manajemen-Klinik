import 'dart:convert' show jsonEncode;
import 'dart:io' show stdout, stdin, Directory, File;

import 'Aset/Pasien.dart';
import 'Aset/Item/Validasi.dart';

void main() {

  _initDataFolder();

  bool running = true;

  while (running) {
    _tampilkanMenu();

    int pilihan = readIntInRange("Pilih menu", 1, 5);

    switch (pilihan) {
      case 1:
        print("\n TAMBAH DATA PASIEN");
        print("─" * 40);
        tambahDataPasien();
        break;

      case 2:
        print("\n CARI PASIEN");
        print("─" * 40);
        cariPasien();
        break;

      case 3:
        print("\n DAFTAR PASIEN");
        print("─" * 40);
        lihatDaftarPasien();
        break;

      case 4:
        print("\n  EDIT DATA PASIEN");
        print("─" * 40);
        editDataPasien();
        break;

      case 5:
        print("\n Keluar dari program. Sampai jumpa!");
        running = false;
        break;

      default:
        print("Pilihan tidak valid. Silakan pilih antara 1 hingga 5.");
        break;
    }

    if (running) {
      print("\nTekan Enter untuk kembali ke menu...");
      stdin.readLineSync();
    }
  }
}


void _tampilkanMenu() {
  print("\n" + "═" * 50);
  print("         SISTEM MANAJEMEN RUMAH SAKIT  ");
  print("═" * 50);
  print("  1.   Tambah Data Pasien");
  print("  2.   Cari Pasien");
  print("  3.   Lihat Daftar Pasien");
  print("  4.   Edit Data Pasien");
  print("  5.   Keluar");
  print("─" * 50);
}

void _initDataFolder() {
  const dataDir = 'data';
  const dataFile = 'data/pasien_data.json';

  if (!Directory(dataDir).existsSync()) {
    Directory(dataDir).createSync();
  }

  if (!File(dataFile).existsSync()) {
    File(dataFile).writeAsStringSync('[]');
  }
}


// Fungsi edit data pasien (opsional, bisa dikosongkan jika belum ada)
void editDataPasien() {
  List<Pasien> pasienList = loadPasienData();

  if (pasienList.isEmpty) {
    print("Data pasien masih kosong ");
    return;
  }

  stdout.write("  Masukkan NIK atau ID Pasien yang ingin diedit : ");
  String? input = stdin.readLineSync();
  if (input == null || input.trim().isEmpty) {
    print("Input tidak boleh kosong ⚠️");
    return;
  }

  int index = pasienList.indexWhere(
    (p) => p.id == input.trim() || p.nik == input.trim(),
  );

  if (index == -1) {
    print("Pasien dengan NIK/ID : $input tidak ditemukan ");
    return;
  }

  Pasien pasienLama = pasienList[index];
  print("\n Data pasien ditemukan : ${pasienLama.nama} (${pasienLama.id})");
  print("Kosongkan field untuk mempertahankan nilai lama.\n");

  stdout.write("Nama baru [${pasienLama.nama}] : ");
  String? nama = stdin.readLineSync();
  if (nama != null && nama.trim().isEmpty) nama = null;

  stdout.write("Umur baru [${pasienLama.umur}] : ");
  String? umurStr = stdin.readLineSync();
  int? umur = (umurStr != null && umurStr.trim().isNotEmpty)
      ? int.tryParse(umurStr.trim())
      : null;
  if (umur != null && umur <= 0) {
    print("Umur tidak valid ");
    return;
  }

  stdout.write(
    "Jenis Kelamin baru (L/P) [${pasienLama.jenisKelamin.label}] : ",
  );
  String? genderInput = stdin.readLineSync();
  JenisKelamin? jenisKelamin;
  if (genderInput != null && genderInput.trim().isNotEmpty) {
    jenisKelamin = JenisKelaminExtension.fromInput(genderInput.trim());
    if (jenisKelamin == null) {
      print("Jenis kelamin tidak valid ");
      return;
    }
  }

  stdout.write("No Handphone baru [${pasienLama.noHandphone}] : ");
  String? noHp = stdin.readLineSync();
  if (noHp != null && noHp.trim().isEmpty) noHp = null;

  stdout.write("Alamat baru [${pasienLama.alamat}] : ");
  String? alamat = stdin.readLineSync();
  if (alamat != null && alamat.trim().isEmpty) alamat = null;

  // Update data pasien
  pasienList[index] = Pasien(
    id: pasienLama.id,
    nik: pasienLama.nik,
    nama: nama?.trim() ?? pasienLama.nama,
    umur: umur ?? pasienLama.umur,
    jenisKelamin: jenisKelamin ?? pasienLama.jenisKelamin,
    noHandphone: noHp?.trim() ?? pasienLama.noHandphone,
    alamat: alamat?.trim() ?? pasienLama.alamat,
  );

  // Simpan ke file
  String jsonData = jsonEncode(pasienList.map((p) => p.toJson()).toList());
  File('data/pasien_data.json').writeAsStringSync(jsonData);

  print(" Data pasien ${pasienList[index].nama} berhasil diperbarui!");
}