class SiswaModel {
  final int id;
  final String nama;
  final String kelas;
  final String ruangan;

  SiswaModel({
    required this.id,
    required this.nama,
    required this.kelas,
    required this.ruangan,
  });

  factory SiswaModel.fromJson(Map<String, dynamic> json) {
    return SiswaModel(
      id: json['id'],
      nama: json['nama'],
      kelas: json['kelas'],
      ruangan: json['ruangan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'kelas': kelas,
      'ruangan': ruangan,
    };
  }
}