class EmpresaCliente {
  final String id;
  final String nome;
  final String nif;
  final String telefone;
  final String endereco;

  const EmpresaCliente({
    required this.id,
    required this.nome,
    required this.nif,
    this.telefone = '',
    this.endereco = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'nif': nif,
      'telefone': telefone,
      'endereco': endereco,
    };
  }

  factory EmpresaCliente.fromMap(Map<String, dynamic> map) {
    return EmpresaCliente(
      id: (map['id'] ?? '').toString(),
      nome: (map['nome'] ?? '').toString(),
      nif: (map['nif'] ?? '').toString(),
      telefone: (map['telefone'] ?? '').toString(),
      endereco: (map['endereco'] ?? '').toString(),
    );
  }
}
