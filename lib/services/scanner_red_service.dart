import 'dart:async';
import 'dart:io';
import '../models/dispositivo_red.dart';

class ScannerRedService {
  Future<String?> obtenerIpLocal() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLinkLocal: false,
    );

    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        if (!addr.isLoopback && addr.address.startsWith('192.168.')) {
          return addr.address;
        }
      }
    }
    return null;
  }

  Future<List<DispositivoRed>> escanearSubred(
    String ipLocal, {
    void Function(int revisados, int total)? onProgreso,
  }) async {
    final partes = ipLocal.split('.');
    if (partes.length != 4) return [];
    final prefijo = '${partes[0]}.${partes[1]}.${partes[2]}';

    final encontrados = <DispositivoRed>[];
    const totalHosts = 254;
    const tamanoLote = 32;

    for (int inicio = 1; inicio <= totalHosts; inicio += tamanoLote) {
      final fin = (inicio + tamanoLote - 1).clamp(1, totalHosts);
      final tareas = <Future<DispositivoRed?>>[];

      for (int host = inicio; host <= fin; host++) {
        final ip = '$prefijo.$host';
        tareas.add(_sondearHost(ip, esPropio: ip == ipLocal));
      }

      final resultados = await Future.wait(tareas);
      for (final item in resultados) {
        if (item != null) {
          encontrados.add(item);
        }
      }

      onProgreso?.call(fin, totalHosts);
    }

    encontrados.sort((a, b) {
      final ultA = int.tryParse(a.ip.split('.').last) ?? 0;
      final ultB = int.tryParse(b.ip.split('.').last) ?? 0;
      return ultA.compareTo(ultB);
    });

    return encontrados;
  }

  Future<DispositivoRed?> _sondearHost(String ip, {bool esPropio = false}) async {
    final puertosPrueba = [80, 443, 554, 8080, 62078, 9100];
    final stopwatch = Stopwatch()..start();

    for (final puerto in puertosPrueba) {
      try {
        final socket = await Socket.connect(
          ip,
          puerto,
          timeout: const Duration(milliseconds: 220),
        );
        stopwatch.stop();
        socket.destroy();

        String hostName = esPropio ? 'Este teléfono' : ip;
        try {
          final reverse = await InternetAddress(ip).reverse();
          if (reverse.host.isNotEmpty && reverse.host != ip) {
            hostName = reverse.host;
          }
        } catch (_) {}

        return DispositivoRed(
          ip: ip,
          hostname: hostName,
          apodo: ip.endsWith('.1') ? 'Router TP-Link' : '',
          online: true,
          latenciaMs: stopwatch.elapsedMilliseconds,
        );
      } catch (_) {}
    }

    if (esPropio) {
      return DispositivoRed(
        ip: ip,
        hostname: 'Este teléfono',
        online: true,
        latenciaMs: 1,
      );
    }

    return null;
  }
}