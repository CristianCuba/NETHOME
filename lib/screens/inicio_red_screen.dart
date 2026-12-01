import 'package:flutter/material.dart';
import '../models/dispositivo_red.dart';
import '../services/router_service.dart';
import '../services/scanner_red_service.dart';

class InicioRedScreen extends StatefulWidget {
  const InicioRedScreen({super.key});

  @override
  State<InicioRedScreen> createState() => _InicioRedScreenState();
}

class _InicioRedScreenState extends State<InicioRedScreen> {
  final ScannerRedService _scanner = ScannerRedService();
  final RouterService _router = RouterService();

  List<DispositivoRed> _dispositivos = [];
  String _ipLocal = 'Detectando...';
  bool _routerAlcanzable = false;
  bool _escaneando = false;
  double _progreso = 0;

  @override
  void initState() {
    super.initState();
    _iniciarEscaneo();
  }

  Future<void> _iniciarEscaneo() async {
    setState(() {
      _escaneando = true;
      _progreso = 0;
    });

    final ip = await _scanner.obtenerIpLocal();
    final routerOk = await _router.verificarAccesoPanel();

    if (!mounted) return;

    if (ip == null) {
      setState(() {
        _ipLocal = 'Sin conexión Wi-Fi (192.168.x)';
        _routerAlcanzable = routerOk;
        _escaneando = false;
      });
      return;
    }

    setState(() {
      _ipLocal = ip;
      _routerAlcanzable = routerOk;
    });

    final lista = await _scanner.escanearSubred(
      ip,
      onProgreso: (revisados, total) {
        if (mounted) {
          setState(() => _progreso = revisados / total);
        }
      },
    );

    if (mounted) {
      setState(() {
        _dispositivos = lista;
        _escaneando = false;
      });
    }
  }

  Future<void> _editarApodo(DispositivoRed item) async {
    final controller = TextEditingController(text: item.apodo);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Asignar apodo'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Ej: TV Sala, Celular Visita'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (nuevo != null) {
      setState(() => item.apodo = nuevo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NETHOME — Mi Red Wi-Fi'),
        actions: [
          IconButton(
            onPressed: _escaneando ? null : _iniciarEscaneo,
            icon: const Icon(Icons.refresh),
            tooltip: 'Escanear red',
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.router),
            title: Text('Tu IP: $_ipLocal'),
            subtitle: Text(
              'Dispositivos: ${_dispositivos.length} • Router 192.168.1.1: ${_routerAlcanzable ? "Detectado" : "No responde"}',
            ),
          ),
          if (_escaneando) LinearProgressIndicator(value: _progreso),
          Expanded(
            child: _dispositivos.isEmpty && !_escaneando
                ? const Center(child: Text('No se encontraron dispositivos activos'))
                : ListView.builder(
                    itemCount: _dispositivos.length,
                    itemBuilder: (context, index) {
                      final d = _dispositivos[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: ListTile(
                          onTap: () => _editarApodo(d),
                          leading: Icon(
                            d.bloqueado ? Icons.block : Icons.devices,
                            color: d.bloqueado ? Colors.redAccent : Colors.greenAccent,
                          ),
                          title: Text(d.nombreVisible),
                          subtitle: Text(
                            'IP: ${d.ip}${d.latenciaMs != null ? ' • ${d.latenciaMs} ms' : ''}',
                          ),
                          trailing: Switch(
                            value: !d.bloqueado,
                            onChanged: (permitido) async {
                              final bloquear = !permitido;
                              setState(() => d.bloqueado = bloquear);
                              await _router.cambiarEstadoBloqueo(
                                ip: d.ip,
                                mac: d.mac,
                                bloquear: bloquear,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}