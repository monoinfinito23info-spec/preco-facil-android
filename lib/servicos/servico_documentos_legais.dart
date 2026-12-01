import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import '../modelos/documento_legal.dart';

class ServicoDocumentosLegais {
  static const List<DocumentoLegal> documentos = [
    DocumentoLegal(
      id: 'regime-precos',
      titulo: 'Regime Jurídico dos Preços',
      referencia: 'Decreto Presidencial n.º 206/11, de 29 de Julho',
      descricao: 'Referência para enquadramento dos regimes de preços em Angola.',
      conteudo: [
        'Use esta referência para identificar as regras de formação e aplicação de preços. '
            'A classificação de cada bem ou serviço deve ser confirmada na lista e nos actos '
            'normativos actualmente em vigor.',
        'Não presuma que um produto é de preço livre ou que uma margem comercial específica '
            'é permitida sem verificar a classificação oficial e as alterações posteriores.',
      ],
      fonte: 'Diário da República de Angola; confirme a versão vigente.',
      assetPath: 'assets/documentos_legais/regime_precos.pdf',
    ),
    DocumentoLegal(
      id: 'defesa-consumidor',
      titulo: 'Lei de Defesa do Consumidor',
      referencia: 'Lei n.º 15/03, de 22 de Julho',
      descricao: 'Norma geral de protecção do consumidor.',
      conteudo: [
        'A informação apresentada ao consumidor deve ser clara, verdadeira e não enganosa. '
            'Mantenha os preços e as condições de venda visíveis antes da compra.',
        'Conserve facturas e documentação da operação e trate reclamações de forma diligente. '
            'Consulte o texto oficial para os direitos, deveres e procedimentos aplicáveis.',
      ],
      fonte: 'Diário da República de Angola; confirme a versão vigente.',
      assetPath: 'assets/documentos_legais/lei_defesa_consumidor.pdf',
    ),
    DocumentoLegal(
      id: 'concorrencia',
      titulo: 'Lei da Concorrência',
      referencia: 'Lei n.º 5/18, de 10 de Maio',
      descricao: 'Norma de enquadramento da concorrência no mercado.',
      conteudo: [
        'As decisões de preço devem ser tomadas de forma independente e documentada. '
            'Evite acordos ou troca de informação comercial sensível com concorrentes.',
        'Esta ficha é apenas informativa. A aplicação concreta depende do texto legal vigente '
            'e da actividade exercida.',
      ],
      fonte: 'Diário da República de Angola; confirme a versão vigente.',
      assetPath: 'assets/documentos_legais/lei_concorrencia.pdf',
    ),
    DocumentoLegal(
      id: 'aniesa',
      titulo: 'Criação e atribuições da ANIESA',
      referencia: 'Decreto Presidencial n.º 267/20, de 16 de Outubro',
      descricao: 'Diploma de criação da Autoridade Nacional de Inspecção Económica e Segurança Alimentar.',
      conteudo: [
        'A ANIESA é um serviço especializado de fiscalização económica e de segurança alimentar. '
            'O seu portal institucional descreve o âmbito de fiscalização de bens e actividades '
            'colocados no circuito comercial.',
        'Consulte o portal institucional e o Diário da República para confirmar atribuições, '
            'procedimentos e alterações orgânicas posteriores.',
      ],
      fonte: 'Portal institucional ANIESA: https://aniesa.gov.ao/web/sobrenos',
      assetPath: 'assets/documentos_legais/decreto_aniesa.pdf',
    ),
    DocumentoLegal(
      id: 'guia-prevencao-multas',
      titulo: 'Guia prático de conformidade e fiscalização',
      referencia: 'ANIESA e demais autoridades de fiscalização',
      descricao: 'Lista de verificação prática para reduzir erros em loja e na documentação.',
      conteudo: [
        'Antes de abrir: afixe os preços em local visível, identifique claramente o produto, '
            'a unidade de venda e eventuais condições. Confirme se o produto está sujeito a '
            'preço fixado ou vigiado e aplique a regra vigente.',
        'Durante a venda: pratique o preço anunciado, emita e entregue factura ou documento '
            'fiscal aplicável, use instrumentos de medição adequados e não esconda encargos '
            'obrigatórios ou condições relevantes.',
        'Stock e segurança: guarde facturas de compra e documentos de origem; controle validade, '
            'lote, rotulagem, conservação e higiene, em especial para produtos alimentares.',
        'Numa fiscalização: coopere, identifique o responsável, apresente registos solicitados '
            'e peça cópia do auto ou relatório. Leia o documento antes de assinar e registe '
            'observações factuais quando necessário.',
        'Não obstrua a inspecção nem pague valores sem documento oficial. Registe a identificação '
            'dos agentes e procure a ANIESA, a administração competente ou apoio jurídico para '
            'esclarecer notificações e prazos.',
        'As infracções, coimas, competências e prazos dependem da legislação aplicável e da sua '
            'versão vigente. Esta lista é educativa, não promete evitar multas e não substitui '
            'aconselhamento jurídico.',
      ],
      fonte: 'Portal institucional ANIESA: https://aniesa.gov.ao/',
      assetPath: 'assets/documentos_legais/guia_conformidade.pdf',
    ),
  ];

  static Future<Uint8List> obterPdf(DocumentoLegal documento) async {
    try {
      final dados = await rootBundle.load(documento.assetPath);
      return dados.buffer.asUint8List();
    } on FlutterError {
      return _gerarFichaLocal(documento);
    }
  }

  static Future<Uint8List> _gerarFichaLocal(DocumentoLegal documento) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        build: (_) => [
          pw.Text(
            'PREÇO - FÁCIL',
            style: const pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold),
          ),
          const pw.SizedBox(height: 8),
          pw.Text(
            documento.titulo,
            style: const pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(documento.referencia),
          const pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(border: pw.Border.all()),
            child: pw.Text(
              'FICHA DE REFERÊNCIA LOCAL — NÃO É O TEXTO OFICIAL DO DIPLOMA',
              style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          const pw.SizedBox(height: 14),
          pw.Text(documento.descricao),
          const pw.SizedBox(height: 10),
          ...documento.conteudo.map(
            (paragrafo) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text(paragrafo),
            ),
          ),
          const pw.SizedBox(height: 12),
          pw.Text('Fonte indicada: ${documento.fonte}'),
          const pw.SizedBox(height: 18),
          pw.Text(
            'Material educativo gerado offline. Não substitui consulta do diploma oficial, '
            'das alterações em vigor nem aconselhamento jurídico.',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    return pdf.save();
  }
}
