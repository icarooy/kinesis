/// "há 38 minutos", "há cerca de 2 horas", "há 3 dias"...
String tempoRelativo(DateTime data, {DateTime? agora}) {
  final diff = (agora ?? DateTime.now()).difference(data);
  final min = diff.inMinutes;

  if (min < 1) return 'agora mesmo';
  if (min < 45) return min == 1 ? 'há 1 minuto' : 'há $min minutos';
  if (min < 90) return 'há cerca de 1 hora';

  final horas = (min / 60).round();
  if (horas < 24) return 'há cerca de $horas horas';

  final dias = (horas / 24).round();
  if (dias < 30) return dias == 1 ? 'há 1 dia' : 'há $dias dias';

  final meses = (dias / 30).round();
  if (meses < 12) return meses == 1 ? 'há cerca de 1 mês' : 'há $meses meses';

  final anos = (meses / 12).round();
  return anos == 1 ? 'há cerca de 1 ano' : 'há $anos anos';
}
