import 'dart:convert';
import 'dart:io';
import '../modelos/empresa_cliente.dart';
import '../modelos/folha_precos.dart';
import '../modelos/item_historico.dart';

class ArmazenamentoLocal {
  static const String nomeArquivoHistorico = 'historico_folhas_precos.json';
  static const String nomeArquivoEmpresas = 'empresas_clientes.json';
  static const String nomeArquivoItensLegado = 'itens_historico_legado.json';

  static String serializarFolhas(List<FolhaPrecos> folhas) {
    return jsonEncode(folhas.map((e) => e.toMap()).toList());
  }

  static List<FolhaPrecos> deserializarFolhas(String conteudoJson) {
    if (conteudoJson.trim().isEmpty) return [];
    final decoded = jsonDecode(conteudoJson);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => FolhaPrecos.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  static String serializarEmpresas(List<EmpresaCliente> empresas) {
    return jsonEncode(empresas.map((e) => e.toMap()).toList());
  }

  static List<EmpresaCliente> deserializarEmpresas(String conteudoJson) {
    if (conteudoJson.trim().isEmpty) return [];
    final decoded = jsonDecode(conteudoJson);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => EmpresaCliente.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  static String serializarLista(List<ItemHistoricoPreco> itens) {
    return jsonEncode(itens.map((e) => e.toMap()).toList());
  }

  static List<ItemHistoricoPreco> deserializarLista(String conteudoJson) {
    if (conteudoJson.trim().isEmpty) return [];
    final decoded = jsonDecode(conteudoJson);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => ItemHistoricoPreco.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  static Future<String> lerTextoSeguro(File arquivo) async {
    if (!await arquivo.exists()) return '';
    return arquivo.readAsString();
  }

  static Future<void> gravarTextoSeguro(File arquivo, String conteudo) async {
    await arquivo.parent.create(recursive: true);
    await arquivo.writeAsString(conteudo, flush: true);
  }
}
