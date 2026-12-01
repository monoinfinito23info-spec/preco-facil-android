import 'package:material_ui/material_ui.dart';
import '../modelos/empresa_cliente.dart';

class TelaEmpresaCliente extends StatefulWidget {
  final List<EmpresaCliente> catalogo;
  final EmpresaCliente? selecionada;
  final ValueChanged<EmpresaCliente>? onRemoverEmpresa;

  const TelaEmpresaCliente({
    super.key,
    this.catalogo = const [],
    this.selecionada,
    this.onRemoverEmpresa,
  });

  @override
  State<TelaEmpresaCliente> createState() => _TelaEmpresaClienteState();
}

class _TelaEmpresaClienteState extends State<TelaEmpresaCliente> {
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _nifCtrl;
  late final TextEditingController _telCtrl;
  late final TextEditingController _endCtrl;
  late List<EmpresaCliente> _lista;

  @override
  void initState() {
    super.initState();
    _lista = List<EmpresaCliente>.from(widget.catalogo);
    _nomeCtrl = TextEditingController(text: widget.selecionada?.nome ?? '');
    _nifCtrl = TextEditingController(text: widget.selecionada?.nif ?? '');
    _telCtrl = TextEditingController(text: widget.selecionada?.telefone ?? '');
    _endCtrl = TextEditingController(text: widget.selecionada?.endereco ?? '');
  }

  void _guardarEmpresa() {
    final nome = _nomeCtrl.text.trim();
    final nif = _nifCtrl.text.trim();
    if (nome.isEmpty && nif.isEmpty) return;

    final nova = EmpresaCliente(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nome: nome.isEmpty ? 'Empresa sem nome' : nome,
      nif: nif,
      telefone: _telCtrl.text.trim(),
      endereco: _endCtrl.text.trim(),
    );

    setState(() {
      _lista.insert(0, nova);
    });

    Navigator.of(context).pop(nova);
  }

  Future<void> _removerEmpresa(EmpresaCliente empresa) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover do catálogo?'),
        content: Text(
          'A empresa "${empresa.nome}" será removida do catálogo. '
          'As folhas já geradas permanecem no histórico como registos autónomos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() {
      _lista.removeWhere((item) => item.id == empresa.id);
    });
    widget.onRemoverEmpresa?.call(empresa);
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _nifCtrl.dispose();
    _telCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PREÇO - FÁCIL | Catálogo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Empresa / Cliente',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nifCtrl,
                      decoration: const InputDecoration(
                        labelText: 'NIF',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _telCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Telefone (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _endCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Endereço (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: _guardarEmpresa,
                        icon: const Icon(Icons.check),
                        label: const Text('Guardar e Usar na Folha'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Catálogo Guardado',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_lista.isEmpty)
              const Text('Nenhuma empresa no catálogo ainda.')
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _lista.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final emp = _lista[index];
                  return Card(
                    child: ListTile(
                      title: Text(emp.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('NIF: ${emp.nif.isEmpty ? "-" : emp.nif}'),
                      onTap: () => Navigator.of(context).pop(emp),
                      trailing: IconButton(
                        tooltip: 'Remover do catálogo',
                        onPressed: () => _removerEmpresa(emp),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
