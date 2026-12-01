import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import '../modelos/documento_legal.dart';
import '../servicos/servico_documentos_legais.dart';

class TelaLegislacaoMultas extends StatefulWidget {
  const TelaLegislacaoMultas({super.key});

  @override
  State<TelaLegislacaoMultas> createState() => _TelaLegislacaoMultasState();
}

class _TelaLegislacaoMultasState extends State<TelaLegislacaoMultas> {
  final Set<String> _aDescarregar = {};

  Future<void> _descarregar(DocumentoLegal documento) async {
    if (_aDescarregar.contains(documento.id)) return;
    setState(() => _aDescarregar.add(documento.id));
    try {
      final bytes = await ServicoDocumentosLegais.obterPdf(documento);
      await Printing.sharePdf(
        bytes: bytes,
        filename: '${documento.id}.pdf',
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível gerar/partilhar o PDF: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _aDescarregar.remove(documento.id));
    }
  }

  Widget _regime(String titulo, String descricao, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(descricao),
      isThreeLine: true,
    );
  }

  Widget _cartaoDocumento(DocumentoLegal documento) {
    final ocupado = _aDescarregar.contains(documento.id);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.picture_as_pdf_outlined),
        title: Text(documento.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${documento.referencia}\n${documento.descricao}'),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Descarregar PDF',
          onPressed: ocupado ? null : () => _descarregar(documento),
          icon: ocupado
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download_outlined),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PREÇO - FÁCIL | Legislação')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Informação geral para apoio ao comerciante. A classificação dos produtos, '
                'as regras, competências e sanções podem ser alteradas: confirme sempre o '
                'texto oficial vigente e obtenha aconselhamento jurídico quando necessário.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Regimes de preços',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Card(
            child: Column(
              children: [
                _regime(
                  'Preços Fixados',
                  'O preço é determinado ou limitado por acto oficial para os bens/serviços '
                  'abrangidos. Não ultrapasse o limite aplicável nem presuma que pode alterá-lo.',
                  Icons.lock_outline,
                ),
                const Divider(height: 1),
                _regime(
                  'Preços Vigiados',
                  'A formação e evolução do preço estão sujeitas a acompanhamento e regras '
                  'próprias. Verifique a lista oficial, os deveres de informação e os actos '
                  'em vigor para o produto.',
                  Icons.visibility_outlined,
                ),
                const Divider(height: 1),
                _regime(
                  'Preços Livres',
                  'Em regra, o operador forma o preço no mercado, sem prejuízo das normas '
                  'sobre concorrência, informação ao consumidor, facturação e outras regras '
                  'aplicáveis.',
                  Icons.price_change_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Fiscalização e ANIESA',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'A ANIESA (Autoridade Nacional de Inspecção Económica e Segurança Alimentar) '
                'fiscaliza bens e actividades no circuito comercial, incluindo matérias '
                'económicas e de segurança alimentar. Outras autoridades podem intervir '
                'conforme a matéria. Coopere com os agentes, mantenha documentos organizados '
                'e solicite cópia de autos, notificações e prazos. As coimas dependem da '
                'infracção e do diploma vigente; esta secção não fixa valores nem substitui '
                'a consulta jurídica.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Conselhos práticos para reduzir riscos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Afixe preços legíveis e confirme a categoria oficial de cada produto.'),
                  SizedBox(height: 7),
                  Text('• Garanta que o preço cobrado corresponde ao anunciado e informe encargos.'),
                  SizedBox(height: 7),
                  Text('• Emita factura/documento fiscal e guarde comprovativos de compra e origem.'),
                  SizedBox(height: 7),
                  Text('• Controle validade, lote, rótulos, conservação, higiene e instrumentos de medida.'),
                  SizedBox(height: 7),
                  Text('• Na inspecção, coopere, registe os pedidos e guarde cópia do auto/notificação.'),
                  SizedBox(height: 7),
                  Text('• Não obstrua a fiscalização nem pague valores sem documento oficial.'),
                  SizedBox(height: 7),
                  Text('• Confirme prazos de resposta/contestação com a autoridade ou apoio jurídico.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'PDFs de referência',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Quando um PDF oficial não estiver incluído nos assets, o botão gera uma ficha '
              'informativa local. A ficha não é o texto oficial do diploma; confirme a versão '
              'consolidada no Diário da República ou no portal da ANIESA.',
            ),
          ),
          ...ServicoDocumentosLegais.documentos.map(_cartaoDocumento),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
