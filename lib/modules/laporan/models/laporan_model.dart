class LaporanModel {
  final int id;
  final String kategori;
  final String kategoriLabel;
  final String judul;
  final String deskripsi;
  final String status;
  final String? tindakanSuperadmin;
  final int? pekerjaanId;
  final String? namaPekerjaan;
  final String? namaTerlapor;
  final String? buktiUrl;
  final DateTime tanggal;

  const LaporanModel({
    required this.id,
    required this.kategori,
    required this.kategoriLabel,
    required this.judul,
    required this.deskripsi,
    required this.status,
    this.tindakanSuperadmin,
    this.pekerjaanId,
    this.namaPekerjaan,
    this.namaTerlapor,
    this.buktiUrl,
    required this.tanggal,
  });

  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      kategori: json['kategori']?.toString() ?? 'lainnya',
      kategoriLabel: json['kategori_label']?.toString() ?? 'Laporan Lainnya',
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      status: json['status']?.toString() ?? 'menunggu',
      tindakanSuperadmin: json['tindakan_superadmin']?.toString(),
      pekerjaanId: int.tryParse('${json['pekerjaan_id'] ?? ''}'),
      namaPekerjaan: json['nama_pekerjaan']?.toString(),
      namaTerlapor: json['nama_terlapor']?.toString(),
      buktiUrl: json['bukti_url']?.toString(),
      tanggal: DateTime.tryParse('${json['tanggal'] ?? ''}') ?? DateTime.now(),
    );
  }
}
