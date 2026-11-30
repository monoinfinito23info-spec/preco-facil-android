import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServicoLicenca {
  static const String _chaveIdInstalacao = 'pf_mono_infinito_install_id';
  static const String _chaveLicencaAtiva = 'pf_mono_infinito_license_key';
  static const String _chaveClienteLicenciado = 'pf_mono_infinito_cliente';
  static const String _chaveNifLicenciado = 'pf_mono_infinito_nif';

  // Segredo interno da fabricante MONO INFINITO (altere se desejar antes de compilar)
  static const String _segredoFabricante = 'MONO_INFINITO_PRECO_FACIL_AO_2026';

  static Future<String> obterOuCriarIdInstalacao() async {
    final prefs = await SharedPreferences.getInstance();
    final existente = prefs.getString(_chaveIdInstalacao);
    if (existente != null && existente.isNotEmpty) {
      return existente;
    }

    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    String bloco(int len) =>
        List.generate(len, (_) => chars[rnd.nextInt(chars.length)]).join();

    final novoId = 'PF-${bloco(4)}-${bloco(4)}';
    await prefs.setString(_chaveIdInstalacao, novoId);
    return novoId;
  }

  /// Gera a chave oficial esperada para um determinado ID de instalacao.
  static String gerarChaveParaInstalacao(String installId) {
    final normalizado = installId.trim().toUpperCase();
    final bytes = utf8.encode('$normalizado|$_segredoFabricante');
    final digest = sha256.convert(bytes).toString().toUpperCase();
    final p1 = digest.substring(0, 4);
    final p2 = digest.substring(4, 8);
    final p3 = digest.substring(8, 12);
    return 'MI-$p1-$p2-$p3';
  }

  static bool validarChave(String installId, String chaveDigitada) {
    final limpa = chaveDigitada.trim().toUpperCase();
    if (limpa.isEmpty) return false;
    return limpa == gerarChaveParaInstalacao(installId);
  }

  static Future<bool> estaLicenciado() async {
    final prefs = await SharedPreferences.getInstance();
    final id = await obterOuCriarIdInstalacao();
    final salva = prefs.getString(_chaveLicencaAtiva) ?? '';
    return validarChave(id, salva);
  }

  static Future<bool> ativarLicenca({
    required String installId,
    required String chave,
    String cliente = '',
    String nif = '',
  }) async {
    if (!validarChave(installId, chave)) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveLicencaAtiva, chave.trim().toUpperCase());
    await prefs.setString(_chaveClienteLicenciado, cliente.trim());
    await prefs.setString(_chaveNifLicenciado, nif.trim());
    return true;
  }

  static Future> obterDadosLicenca() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'cliente': prefs.getString(_chaveClienteLicenciado) ?? '',
      'nif': prefs.getString(_chaveNifLicenciado) ?? '',
      'chave': prefs.getString(_chaveLicencaAtiva) ?? '',
    };
  }
}
