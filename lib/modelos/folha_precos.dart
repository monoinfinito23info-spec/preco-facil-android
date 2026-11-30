import 'item_lancado.dart';

class FolhaPrecos {
  final String id;
  final String referencia;
  final String empresa;
  final String nif;
  final DateTime criadoEm;
  final List<ItemLancado> itens;
  final String elaboradoPor;
  final String conferente;
  final String aprovadoPor;

  const FolhaPrecos({
    required this.id,
    required this.referencia,
    required this.empresa,
    required this.nif,
    required this.criadoEm,
    this.itens = const [],
    this.elaboradoPor = '',
    this.conferente = '',
    this.aprovadoPor = '',
  });

  int get totalItens => itens.length;

  double get totalCompra {
    return itens.fold(0.0, (acc, item) => acc + item.compraAjustada);
  }

  double get totalDt {
    return itens.fold(0.0, (acc, item) => acc + item.encargosDt);
  }

  double get totalGerais {
    return itens.fold(0.0, (acc, item) => acc + item.gerais);
  }

  double get totalMargem {
    return itens.fold(0.0, (acc, item) => acc + item.valorMargem);
  }

  double get totalPvg {
    return itens.fold(0.0, (acc, item) => acc + item.pvg);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'referencia': referencia,
      'empresa': empresa,
      'nif': nif,
      'criadoEm': criadoEm.toIso8601String(),
      'itens': itens.map((e) => e.toMap()).toList(),
      'elaboradoPor': elaboradoPor,
      'conferente': conferente,
      'aprovadoPor': aprovadoPor,
    };
  }

  factory FolhaPrecos.fromMap(Map<String, dynamic> map) {
    final rawItens = map['itens'];
    final listaItens = rawItens is List
        ? rawItens
            .whereType()
            .map((m) => ItemLancado.fromMap(Map<String, dynamic>.from(m)))
            .toList()
        : <ItemLancado>[];

    return FolhaPrecos(
      id: (map['id'] ?? '').toString(),
      referencia: (map['referencia'] ?? '').toString(),
      empresa: (map['empresa'] ?? '').toString(),
      nif: (map['nif'] ?? '').toString(),
      criadoEm: DateTime.tryParse((map['criadoEm'] ?? '').toString()) ?? DateTime.now(),
      itens: listaItens,
      elaboradoPor: (map['elaboradoPor'] ?? '').toString(),
      conferente: (map['conferente'] ?? '').toString(),
      aprovadoPor: (map['aprovadoPor'] ?? '').toString(),
    );
  }
}
