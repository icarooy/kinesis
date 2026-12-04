// [Slide Entidades] Turma: pertence ao Clube (1:N) e tem vários Atletas (1:N).
/// Uma turma do clube.
class Turma {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final String codigo;
  final String nome;
  final String modalidade;
  final String horario;
  final int atletas;
  final String local;
  final int diasPorSemana;
  final String professor;
  final String categoria;

  /// Dias de treino abreviados, ex.: "Ter/Qui".
  final String dias;
  final int vitorias;

  /// Presença média em %.
  final int presenca;

  const Turma({
    this.id = '',
    required this.codigo,
    required this.nome,
    required this.modalidade,
    required this.horario,
    required this.atletas,
    required this.local,
    required this.diasPorSemana,
    required this.professor,
    required this.categoria,
    this.dias = '',
    this.vitorias = 0,
    this.presenca = 0,
  });

  /// Cópia com o id do documento recém-criado.
  Turma comId(String novoId) => Turma(
    id: novoId,
    codigo: codigo,
    nome: nome,
    modalidade: modalidade,
    horario: horario,
    atletas: atletas,
    local: local,
    diasPorSemana: diasPorSemana,
    professor: professor,
    categoria: categoria,
    dias: dias,
    vitorias: vitorias,
    presenca: presenca,
  );

  /// Cópia com a presença média calculada pelas chamadas.
  Turma com({int? presenca}) => Turma(
    id: id,
    codigo: codigo,
    nome: nome,
    modalidade: modalidade,
    horario: horario,
    atletas: atletas,
    local: local,
    diasPorSemana: diasPorSemana,
    professor: professor,
    categoria: categoria,
    dias: dias,
    vitorias: vitorias,
    presenca: presenca ?? this.presenca,
  );
}

// TODO: trocar pelos dados do backend
const turmasExemplo = [
  Turma(
    codigo: 'TUR-001',
    nome: 'Sub-15 Masculino',
    modalidade: 'Futebol de Campo',
    horario: '18:00',
    atletas: 24,
    local: 'Campo Principal',
    diasPorSemana: 2,
    professor: 'Carlos Silva',
    categoria: 'Sub-15',
    dias: 'Ter/Qui',
    vitorias: 8,
    presenca: 92,
  ),
  Turma(
    codigo: 'TUR-002',
    nome: 'Adulto Misto',
    modalidade: 'Vôlei',
    horario: '20:00',
    atletas: 16,
    local: 'Quadra 2',
    diasPorSemana: 2,
    professor: 'Patrícia Mendes',
    categoria: 'Adulto',
    dias: 'Qua/Sex',
    vitorias: 12,
    presenca: 95,
  ),
  Turma(
    codigo: 'TUR-003',
    nome: 'Iniciante',
    modalidade: 'Basquete',
    horario: '19:00',
    atletas: 18,
    local: 'Quadra 1',
    diasPorSemana: 2,
    professor: 'Marcos Oliveira',
    categoria: 'Iniciante',
    dias: 'Seg/Qua',
    vitorias: 6,
    presenca: 88,
  ),
  Turma(
    codigo: 'TUR-004',
    nome: 'Sub-17 Feminino',
    modalidade: 'Futsal',
    horario: '17:00',
    atletas: 20,
    local: 'Quadra Coberta',
    diasPorSemana: 2,
    professor: 'Paula Ferreira',
    categoria: 'Sub-17',
    dias: 'Ter/Qui',
    vitorias: 10,
    presenca: 90,
  ),
];
