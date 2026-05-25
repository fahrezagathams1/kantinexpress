class MenuModel {
  final int id;
  final String nama;
  final int harga;
  final String kategori;
  final bool tersedia;

  MenuModel({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    required this.tersedia,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'],
      nama: json['nama'],
      harga: json['harga'],
      kategori: json['kategori'],
      tersedia: json['tersedia'] == 1 ? true : false,
    );
  }
}