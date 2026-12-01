import 'dart:convert';
import 'dart:io';

class RouterService {
  final String baseUrl;
  final String usuario;
  final String password;

  RouterService({
    this.baseUrl = 'http://192.168.1.1',
    this.usuario = 'admin',
    this.password = '',
  });

  Future<bool> verificarAccesoPanel() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final uri = Uri.parse('$baseUrl/index.htm');
      final req = await client.getUrl(uri);
      if (password.isNotEmpty) {
        final auth = base64Encode(utf8.encode('$usuario:$password'));
        req.headers.set('Authorization', 'Basic $auth');
      }
      final res = await req.close();
      return res.statusCode == 200 || res.statusCode == 401;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  /// Aquí conectaremos las peticiones reales de bloqueo/desbloqueo en el TD-W8961N
  Future<bool> cambiarEstadoBloqueo({
    required String ip,
    required String mac,
    required bool bloquear,
  }) async {
    // Pendiente de enganchar a la ruta exacta de Firewall/MAC/IP del TD-W8961N
    return true;
  }
}