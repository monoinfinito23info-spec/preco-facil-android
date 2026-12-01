import 'package:flutter_test/flutter_test.dart';
import 'package:preco_facil_android/servicos/servico_documentos_legais.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('disponibiliza quatro referências legais e um guia prático', () {
    expect(ServicoDocumentosLegais.documentos, hasLength(5));
    expect(
      ServicoDocumentosLegais.documentos.last.id,
      'guia-prevencao-multas',
    );
  });

  test('gera um PDF local quando o ficheiro físico não está nos assets', () async {
    final documento = ServicoDocumentosLegais.documentos.first;
    final bytes = await ServicoDocumentosLegais.obterPdf(documento);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
