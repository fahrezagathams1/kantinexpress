class PesananModel {
  final int id;
  final int siswaId;
  final int total;
  final String? catatan;
  final String status;
  final String createdAt;
  final String? isiPesanan;

  PesananModel({
    required this.id,
    required this.siswaId,
    required this.total,
    this.catatan,
    required this.status,
    required this.createdAt,
    this.isiPesanan,
  });

  factory PesananModel.fromJson(Map<String, dynamic> json) {
    return PesananModel(
      id: json['id'],
      siswaId: json['siswa_id'] ?? 0,
      total: json['total'],
      catatan: json['catatan'],
      status: json['status'],
      createdAt: json['created_at'],
      isiPesanan: json['isi_pesanan'],
    );
  }
}