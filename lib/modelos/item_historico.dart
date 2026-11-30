class ItemHistoricoPreco {
  final String id;
  final String mercadoria;
  final double unidades;
  final double compra;
  final double pvr;
  final double pvg;
  final DateTime criadoEm;

  const ItemHistoricoPreco({
    required this.id,
    required this.mercadoria,
    required this.unidades,
    required this.compra,
    required this.pvr,
    required this.pvg,
    required this.criadoEm,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mercadoria': mercadoria,
      'unidades': unidades,
      'compra': compra,
      'pvr': pvr,
      'pvg': pvg,
      'criadoEm': criadoEm.toIso8601String(),
    };
  }

  factory ItemHistoricoPreco.fromMap(Map<String, dynamic> map) {
    return ItemHistoricoPreco(
      id: (map['id'] ?? '').toString(),
      mercadoria: (map['mercadoria'] ?? '').toString(),
      unidades: ((map['unidades'] ?? 0) as num).toDouble(),
      compra: ((map['compra'] ?? 0) as num).toDouble(),
      pvr: ((map['pvr'] ?? 0) as num).toDouble(),
      pvg: ((map['pvg'] ?? 0) as num).toDouble(),
      criadoEm: DateTime.tryParse((map['criadoEm'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
