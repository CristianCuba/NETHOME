class DispositivoRed {
  final String ip;
  final String mac;
  final String hostname;
  String apodo;
  bool online;
  bool bloqueado;
  int? latenciaMs;

  DispositivoRed({
    required this.ip,
    this.mac = 'N/D',
    this.hostname = 'Dispositivo',
    this.apodo = '',
    this.online = true,
    this.bloqueado = false,
    this.latenciaMs,
  });

  String get nombreVisible => apodo.trim().isNotEmpty ? apodo.trim() : hostname;
}