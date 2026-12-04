enum StatusPagamento { emDia, pendente, atrasado }

// [Slide Entidades] Atleta: ficha dentro do clube, ligada a uma Turma por turmaId.
// contaUid é null enquanto o atleta não cria a conta.
/// Atleta do clube (tela de gerenciamento, ranking e membros da turma).
class Atleta {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;

  /// Conta (uid) que usa esta ficha; null se o clube cadastrou e o atleta ainda não entrou.
  final String? contaUid;

  /// Turma em que o atleta está (id do documento); [turma] é o nome, pra exibir.
  final String? turmaId;
  final String nome;
  final int idade;
  final String modalidade;
  final String? turma;
  final String email;
  final String telefone;
  final StatusPagamento pagamento;
  final int pontos;

  /// Estatísticas da temporada (Minha Turma).
  final int gols;
  final int assistencias;
  final int jogos;

  /// Presença nos treinos, em %.
  final int frequencia;
  final DateTime? nascimento;

  /// Camisa e posição em campo (aparecem em "Membros da Turma").
  final int? numero;
  final String? posicao;

  const Atleta({
    this.id = '',
    this.contaUid,
    this.turmaId,
    required this.nome,
    required this.idade,
    required this.modalidade,
    this.turma,
    required this.email,
    required this.telefone,
    this.pagamento = StatusPagamento.emDia,
    this.pontos = 0,
    this.gols = 0,
    this.assistencias = 0,
    this.jogos = 0,
    this.frequencia = 0,
    this.nascimento,
    this.numero,
    this.posicao,
  });

  /// Cópia com o id do documento recém-criado.
  Atleta comId(String novoId) => Atleta(
    id: novoId,
    contaUid: contaUid,
    turmaId: turmaId,
    nome: nome,
    idade: idade,
    modalidade: modalidade,
    turma: turma,
    email: email,
    telefone: telefone,
    pagamento: pagamento,
    pontos: pontos,
    gols: gols,
    assistencias: assistencias,
    jogos: jogos,
    frequencia: frequencia,
    nascimento: nascimento,
    numero: numero,
    posicao: posicao,
  );

  /// Cópia com os valores calculados (frequência pelas chamadas, status pelas cobranças).
  Atleta com({int? frequencia, StatusPagamento? pagamento}) => Atleta(
    id: id,
    contaUid: contaUid,
    turmaId: turmaId,
    nome: nome,
    idade: idade,
    modalidade: modalidade,
    turma: turma,
    email: email,
    telefone: telefone,
    pagamento: pagamento ?? this.pagamento,
    pontos: pontos,
    gols: gols,
    assistencias: assistencias,
    jogos: jogos,
    frequencia: frequencia ?? this.frequencia,
    nascimento: nascimento,
    numero: numero,
    posicao: posicao,
  );
}

// TODO: trocar pelos dados do backend
const atletasExemplo = [
  Atleta(
    nome: 'João Silva',
    idade: 15,
    modalidade: 'Futebol',
    turma: 'Sub-15 Masculino',
    email: 'joao.silva@email.com',
    telefone: '(11) 98765-4321',
    pontos: 38,
    numero: 10,
    posicao: 'MC',
  ),
  Atleta(
    nome: 'Maria Costa',
    idade: 15,
    modalidade: 'Vôlei',
    turma: 'Adulto Misto',
    email: 'maria.costa@email.com',
    telefone: '(11) 98765-1234',
    pontos: 22,
  ),
  Atleta(
    nome: 'Pedro Santos',
    idade: 14,
    modalidade: 'Futebol',
    turma: 'Sub-15 Masculino',
    email: 'pedro.santos@email.com',
    telefone: '(11) 98765-5678',
    pagamento: StatusPagamento.pendente,
    pontos: 26,
    numero: 9,
    posicao: 'ATA',
  ),
  Atleta(
    nome: 'Ana Oliveira',
    idade: 14,
    modalidade: 'Vôlei',
    turma: 'Adulto Misto',
    email: 'ana.oliveira@email.com',
    telefone: '(11) 98765-9012',
    pagamento: StatusPagamento.atrasado,
    pontos: 120,
  ),
  Atleta(
    nome: 'Lucas Mendes',
    idade: 8,
    modalidade: 'Natação',
    email: 'lucas.mendes@email.com',
    telefone: '(11) 98765-3456',
    pontos: 12,
  ),
  Atleta(
    nome: 'Beatriz Lima',
    idade: 11,
    modalidade: 'Futsal',
    turma: 'Sub-17 Feminino',
    email: 'beatriz.lima@email.com',
    telefone: '(11) 98765-7890',
    pontos: 34,
  ),
  Atleta(
    nome: 'Rafael Alves',
    idade: 16,
    modalidade: 'Basquete',
    email: 'rafael.alves@email.com',
    telefone: '(11) 98765-2345',
    pagamento: StatusPagamento.pendente,
    pontos: 8,
  ),
  Atleta(
    nome: 'Lucas Oliveira',
    idade: 15,
    modalidade: 'Futebol',
    turma: 'Sub-15 Masculino',
    email: 'lucas.oliveira@email.com',
    telefone: '(11) 98765-1111',
    pontos: 18,
    numero: 4,
    posicao: 'ZAG',
  ),
  Atleta(
    nome: 'Miguel Costa',
    idade: 14,
    modalidade: 'Futebol',
    turma: 'Sub-15 Masculino',
    email: 'miguel.costa@email.com',
    telefone: '(11) 98765-2222',
    pontos: 15,
    numero: 1,
    posicao: 'GOL',
  ),
];
