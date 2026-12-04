class Anexo {
  const new({
    required this.id,
    required this.nomeOriginal,
    required this.contentType,
    required this.tamanhoBytes,
    required this.urlDownload,
    this.criadoEm,
  });

  factory fromJson(Map<String, dynamic> json) => Anexo(
    id: json['id'] as int,
    nomeOriginal: json['nomeOriginal'] as String,
    contentType: json['contentType'] as String? ?? '',
    tamanhoBytes: (json['tamanhoBytes'] as num).toInt(),
    urlDownload: json['urlDownload'] as String,
    criadoEm: json['criadoEm'] is String
        ? DateTime.tryParse(json['criadoEm'] as String)?.toLocal()
        : null,
  );

  final int id;
  final String nomeOriginal;
  final String contentType;
  final int tamanhoBytes;
  final String urlDownload;
  final DateTime? criadoEm;

  String get tamanhoFormatado {
    if (tamanhoBytes < 1024) return '$tamanhoBytes B';
    if (tamanhoBytes < 1024 * 1024) {
      return '${(tamanhoBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(tamanhoBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
