import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'inspector_intent.dart';
import 'inspector_state.dart';

/// CONTROLLER / STORE (MVI): recibe Intents, opera el hardware y emite
/// un nuevo estado inmutable.
class InspectorController {
  final ValueNotifier<InspectorState> state =
      ValueNotifier<InspectorState>(const InspectorState());

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  final ImagePicker _picker = ImagePicker();

  InspectorController() {
    _player.playerStateStream.listen((ps) {
      if (ps.processingState == ProcessingState.completed) {
        _player.pause();
        _player.seek(Duration.zero);
        _emit(state.value.copyWith(reproduciendoAudio: false));
      }
    });
    refrescarPermisos();
  }

  void _emit(InspectorState s) => state.value = s;

  EstadoPermiso _mapear(PermissionStatus s) {
    if (s.isGranted || s.isLimited) return EstadoPermiso.concedido;
    if (s.isPermanentlyDenied || s.isRestricted) {
      return EstadoPermiso.denegadoPermanente;
    }
    return EstadoPermiso.denegado;
  }

  /// Verifica el estado real de los permisos SIN mostrar diálogos.
  /// Se usa al iniciar y al volver desde Ajustes del sistema.
  Future<void> refrescarPermisos() async {
    final cam = await Permission.camera.status;
    final mic = await Permission.microphone.status;
    _emit(state.value.copyWith(
      permisoCamara: _mapear(cam),
      permisoMicrofono: _mapear(mic),
    ));
  }

  Future<void> _solicitarPermisos() async {
    final res = await [Permission.camera, Permission.microphone].request();
    _emit(state.value.copyWith(
      permisoCamara: _mapear(res[Permission.camera]!),
      permisoMicrofono: _mapear(res[Permission.microphone]!),
    ));
  }

  Future<void> dispatch(InspectorIntent intent) async {
    switch (intent) {
      case VerificarYSolicitarPermisosIntent():
        await refrescarPermisos();
        if (state.value.permisoCamara != EstadoPermiso.concedido ||
            state.value.permisoMicrofono != EstadoPermiso.concedido) {
          await _solicitarPermisos();
        }
        _emit(state.value.copyWith(limpiarError: true));

      case AbrirAjustesSistemaIntent():
        await openAppSettings();
        // Al volver a la app, la View llama refrescarPermisos() (lifecycle).

      case CapturarFotoCampoIntent():
        await _capturarFoto();

      case IniciarGrabacionVozIntent():
        await _iniciarGrabacion();

      case DetenerGrabacionVozIntent():
        await _detenerGrabacion();

      case ReproducirAudioIntent():
        await _reproducir();

      case ActualizarObservacionIntent(:final texto):
        _emit(state.value.copyWith(observacionCampo: texto));

      case SeleccionarHallazgoIntent(:final tipo):
        _emit(state.value.copyWith(tipoHallazgo: tipo));

      case LimpiarReporteIntent():
        final s = state.value;
        _emit(InspectorState(
          permisoCamara: s.permisoCamara,
          permisoMicrofono: s.permisoMicrofono,
        ));
    }
  }

  Future<void> _capturarFoto() async {
    try {
      if (state.value.permisoCamara != EstadoPermiso.concedido) {
        await _solicitarPermisos();
      }
      if (state.value.permisoCamara != EstadoPermiso.concedido) {
        _emit(state.value.copyWith(
          mensajeError: 'Se necesita permiso de cámara para tomar la foto.',
        ));
        return;
      }
      final foto = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
      );
      if (foto != null) {
        _emit(state.value.copyWith(rutaFoto: foto.path, limpiarError: true));
      }
    } catch (e) {
      _emit(state.value.copyWith(mensajeError: 'Error con la cámara: $e'));
    }
  }

  Future<void> _iniciarGrabacion() async {
    try {
      if (state.value.permisoMicrofono != EstadoPermiso.concedido) {
        await _solicitarPermisos();
      }
      if (state.value.permisoMicrofono != EstadoPermiso.concedido) {
        _emit(state.value.copyWith(
          mensajeError: 'Se necesita permiso de micrófono para grabar.',
        ));
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final ruta =
          '${dir.path}/nota_campo_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: ruta,
      );
      _emit(state.value.copyWith(grabandoAudio: true, limpiarError: true));
    } catch (e) {
      _emit(state.value.copyWith(
        grabandoAudio: false,
        mensajeError: 'Error al grabar: $e',
      ));
    }
  }

  Future<void> _detenerGrabacion() async {
    try {
      final ruta = await _recorder.stop();
      _emit(state.value.copyWith(grabandoAudio: false, rutaAudio: ruta));
    } catch (e) {
      _emit(state.value.copyWith(
        grabandoAudio: false,
        mensajeError: 'Error al detener la grabación: $e',
      ));
    }
  }

  Future<void> _reproducir() async {
    final ruta = state.value.rutaAudio;
    if (ruta == null) return;
    try {
      await _player.setFilePath(ruta);
      _emit(state.value.copyWith(reproduciendoAudio: true, limpiarError: true));
      _player.play();
    } catch (e) {
      _emit(state.value.copyWith(
        reproduciendoAudio: false,
        mensajeError: 'Error al reproducir: $e',
      ));
    }
  }

  void dispose() {
    _recorder.dispose();
    _player.dispose();
    state.dispose();
  }
}
