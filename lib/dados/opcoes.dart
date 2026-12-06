/// Listas usadas nos formulários (um lugar só pra manter igual em todas as telas).
library;

const modalidades = [
  'Futebol de Campo',
  'Futsal',
  'Society',
  'Vôlei',
  'Basquete',
  'Handebol',
  'Natação',
  'Atletismo',
  'Judô',
  'Outra',
];

const categorias = [
  'Iniciante',
  'Sub-9',
  'Sub-11',
  'Sub-13',
  'Sub-15',
  'Sub-17',
  'Sub-20',
  'Adulto',
  'Master',
];

/// Sigla -> nome da posição (futebol/futsal).
const posicoes = {
  'GOL': 'Goleiro',
  'ZAG': 'Zagueiro',
  'LD': 'Lateral-Direito',
  'LE': 'Lateral-Esquerdo',
  'VOL': 'Volante',
  'MC': 'Meia-Atacante',
  'MD': 'Meia-Direita',
  'ME': 'Meia-Esquerda',
  'ATA': 'Atacante',
};

const formasPagamento = ['Pix', 'Dinheiro', 'Cartão', 'Transferência'];

/// Junta a lista padrão com um valor já salvo que não esteja nela
/// (pra edição não perder, ex.: modalidade antiga "Futebol").
Map<String, String> opcoesCom(List<String> lista, String? atual) => {
  for (final o in lista) o: o,
  if (atual != null && atual.isNotEmpty && !lista.contains(atual)) atual: atual,
};
