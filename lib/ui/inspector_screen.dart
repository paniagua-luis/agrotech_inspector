import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../mvi/inspector_controller.dart';
import '../mvi/inspector_intent.dart';
import '../mvi/inspector_state.dart';

/// VIEW pasiva (MVI): solo dibuja el estado y envía Intents.
class InspectorScreen extends StatefulWidget {
  const InspectorScreen({super.key});

  @override
  State<InspectorScreen> createState() => _InspectorScreenState();
}

class _InspectorScreenState extends State<InspectorScreen>
    with WidgetsBindingObserver {
  final InspectorController controller = InspectorController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    // Al volver de Ajustes del sistema, se re-verifica el estado real.
    if (lifecycle == AppLifecycleState.resumed) {
      controller.refrescarPermisos();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  Color _color(EstadoPermiso p) {
    switch (p) {
      case EstadoPermiso.concedido:
        return Colors.green;
      case EstadoPermiso.denegado:
        return Colors.orange;
      case EstadoPermiso.denegadoPermanente:
        return Colors.red;
      case EstadoPermiso.desconocido:
        return Colors.grey;
    }
  }

  String _texto(EstadoPermiso p) {
    switch (p) {
      case EstadoPermiso.concedido:
        return 'Concedido';
      case EstadoPermiso.denegado:
        return 'Denegado';
      case EstadoPermiso.denegadoPermanente:
        return 'Bloqueado (ir a Ajustes)';
      case EstadoPermiso.desconocido:
        return 'Sin verificar';
    }
  }

  Widget _semaforo(String nombre, EstadoPermiso p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.circle, color: _color(p), size: 16),
          const SizedBox(width: 8),
          Text('$nombre: ${_texto(p)}'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgroCampo Inspector'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<InspectorState>(
        valueListenable: controller.state,
        builder: (context, s, _) {
          final bloqueado =
              s.permisoCamara == EstadoPermiso.denegadoPermanente ||
                  s.permisoMicrofono == EstadoPermiso.denegadoPermanente;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Banner de error MVI
              if (s.mensajeError != null)
                Card(
                  color: Colors.red.shade100,
                  child: ListTile(
                    leading: const Icon(Icons.error, color: Colors.red),
                    title: Text(s.mensajeError!),
                  ),
                ),

              // Panel de estado de permisos (semáforo)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Permisos',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      _semaforo('Cámara', s.permisoCamara),
                      _semaforo('Micrófono', s.permisoMicrofono),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => controller
                            .dispatch(VerificarYSolicitarPermisosIntent()),
                        child: const Text('Solicitar Permisos'),
                      ),
                      if (bloqueado)
                        OutlinedButton(
                          onPressed: () =>
                              controller.dispatch(AbrirAjustesSistemaIntent()),
                          child: const Text('Ir a Ajustes del Teléfono'),
                        ),
                    ],
                  ),
                ),
              ),

              // Tarjeta de contexto AgroTech
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hallazgo en campo (Tarija)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: s.tipoHallazgo,
                        items: const ['Plaga', 'Helada', 'Granizo', 'Cosecha']
                            .map((e) => DropdownMenuItem<String>(
                                  value: e,
                                  child: Text(e),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            controller.dispatch(SeleccionarHallazgoIntent(v));
                          }
                        },
                      ),
                      TextField(
                        decoration: const InputDecoration(
                          labelText:
                              'Cultivo / Lote (ej. Lote 4, uva Moscatel)',
                        ),
                        onChanged: (t) => controller
                            .dispatch(ActualizarObservacionIntent(t)),
                      ),
                    ],
                  ),
                ),
              ),

              // Módulo cámara
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            controller.dispatch(CapturarFotoCampoIntent()),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Tomar Foto de Evidencia'),
                      ),
                      if (s.rutaFoto != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Image.file(File(s.rutaFoto!), height: 220),
                        ),
                    ],
                  ),
                ),
              ),

              // Módulo micrófono
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              s.grabandoAudio ? Colors.red : null,
                          foregroundColor:
                              s.grabandoAudio ? Colors.white : null,
                        ),
                        onPressed: () => controller.dispatch(
                          s.grabandoAudio
                              ? DetenerGrabacionVozIntent()
                              : IniciarGrabacionVozIntent(),
                        ),
                        icon: Icon(s.grabandoAudio ? Icons.stop : Icons.mic),
                        label: Text(s.grabandoAudio
                            ? 'Detener Grabación'
                            : 'Grabar Nota de Voz'),
                      ),
                      if (s.grabandoAudio)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.fiber_manual_record,
                                  color: Colors.red),
                              Text(' Grabando...'),
                            ],
                          ),
                        ),
                      if (s.rutaAudio != null && !s.grabandoAudio)
                        OutlinedButton.icon(
                          onPressed: () =>
                              controller.dispatch(ReproducirAudioIntent()),
                          icon: Icon(s.reproduciendoAudio
                              ? Icons.volume_up
                              : Icons.play_arrow),
                          label: Text(s.reproduciendoAudio
                              ? 'Reproduciendo...'
                              : 'Reproducir Nota'),
                        ),
                    ],
                  ),
                ),
              ),

              TextButton(
                onPressed: () => controller.dispatch(LimpiarReporteIntent()),
                child: const Text('Limpiar reporte'),
              ),
            ],
          );
        },
      ),
    );
  }
}
