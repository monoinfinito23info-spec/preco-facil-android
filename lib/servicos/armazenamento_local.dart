import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../modelos/empresa_cliente.dart';
import '../modelos/folha_precos.dart';
import '../modelos/item_historico.dart';

class DadosPersistidos {
  final List<FolhaPrecos> folhas;
  final List<EmpresaCliente> empresas;

  const DadosPersistidos({
    required this.folhas,
    required this.empresas,
  });
}

class ArmazenamentoLocal {
  static const String nomeArquivoHistorico = 'historico_folhas_precos.json';
  static const String nomeArquivoEmpresas = 'empresas_clientes.json';
  static const String nomeArquivoItensLegado = 'itens_historico_legado.json';

  static Future<DadosPersistidos> carregarDados() async {
    final pasta = await _pastaDadosAplicacao();
    final pastaLegada = Directory(
      '${Directory.current.path}${Platform.pathSeparator}.dados_preco_facil',
    );
    final arquivoFolhas = File(
      '${pasta.path}${Platform.pathSeparator}$nomeArquivoHistorico',
    );
    final arquivoEmpresas = File(
      '${pasta.path}${Platform.pathSeparator}$nomeArquivoEmpresas',
    );
    final arquivoFolhasLegado = File(
      '${pastaLegada.path}${Platform.pathSeparator}$nomeArquivoHistorico',
    );
    final arquivoEmpresasLegado = File(
      '${pastaLegada.path}${Platform.pathSeparator}$nomeArquivoEmpresas',
    );

    final jsonFolhas = await _lerOuMigrar(arquivoFolhas, arquivoFolhasLegado);
    final jsonEmpresas = await _lerOuMigrar(arquivoEmpresas, arquivoEmpresasLegado);
    return DadosPersistidos(
      folhas: deserializarFolhas(jsonFolhas),
      empresas: deserializarEmpresas(jsonEmpresas),
    );
  }

  static Future<void> gravarDados({
    required List<FolhaPrecos> folhas,
    required List<EmpresaCliente> empresas,
  }) async {
    final pasta = await _pastaDadosAplicacao();
    await gravarTextoSeguro(
      File('${pasta.path}${Platform.pathSeparator}$nomeArquivoHistorico'),
      serializarFolhas(folhas),
    );
    await gravarTextoSeguro(
      File('${pasta.path}${Platform.pathSeparator}$nomeArquivoEmpresas'),
      serializarEmpresas(empresas),
    );
  }

  static Future<Directory> _pastaDadosAplicacao() async {
    final documentos = await getApplicationDocumentsDirectory();
    return Directory(
      '${documentos.path}${Platform.pathSeparator}preco_facil',
    );
  }

  static Future<String> _lerOuMigrar(File destino, File legado) async {
    if (await destino.exists()) return destino.readAsString();
    if (!await legado.exists()) return '';

    final conteudo = await legado.readAsString();
    await gravarTextoSeguro(destino, conteudo);
    return conteudo;
  }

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
