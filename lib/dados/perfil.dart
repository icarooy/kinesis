// [Slide Escopo / Entidades] Os três papéis do app: dono do clube, admin e atleta.
/// Papel do usuário no app. Define as abas e o que ele pode alterar.
enum Papel {
  /// Dono do clube (quem cadastrou o clube).
  clube,

  /// Técnico, treinador ou funcionário. Precisa ser aprovado pelo clube.
  admin,

  /// Atleta/aluno (ou o responsável, usando o mesmo e-mail).
  atleta;

  static Papel deTexto(String? t) => values.firstWhere((p) => p.name == t, orElse: () => atleta);

  /// Clube e admin veem a área de gestão; atleta vê a área do aluno.
  bool get gestor => this != atleta;
}

// [Slide Entidades] Perfil (usuarios/{uid}) N:1 Clube. clubeId é anulável:
// fica null até o usuário entrar num clube.
/// Documento `usuarios/{uid}`: quem está logado e a qual clube pertence.
class Perfil {
  final String uid;
  final String nome;
  final String email;
  final Papel papel;

  /// null enquanto o usuário não digitou o código do clube.
  final String? clubeId;

  /// Ficha do atleta dentro do clube (pode ter sido criada pelo clube antes da conta).
  /// Contas antigas não têm o campo: a ficha é a de id = uid.
  final String? atletaId;
  String get fichaId => atletaId ?? uid;
  final String? cargo;
  final DateTime? nascimento;
  final String? telefone;
  final String? responsavel;
  final String? telefoneResponsavel;

  const Perfil({
    required this.uid,
    required this.nome,
    required this.email,
    required this.papel,
    this.clubeId,
    this.atletaId,
    this.cargo,
    this.nascimento,
    this.telefone,
    this.responsavel,
    this.telefoneResponsavel,
  });
}
