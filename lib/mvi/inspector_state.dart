/// MODEL (MVI): estado inmutable de toda la pantalla.
enum EstadoPermiso { desconocido, concedido, denegado, denegadoPermanente }

class InspectorState {
  final EstadoPermiso permisoCamara;
  final EstadoPermiso permisoMicrofono;
  final bool grabandoAudio;
  final bool reproduciendoAudio;
  final String? rutaFoto;
  final String? rutaAudio;
  final String observacionCampo;
  final String tipoHallazgo;
  final String? mensajeError;

  const InspectorState({
    this.permisoCamara = EstadoPermiso.desconocido,
    this.permisoMicrofono = EstadoPermiso.desconocido,
    this.grabandoAudio = false,
    this.reproduciendoAudio = false,
    this.rutaFoto,
    this.rutaAudio,
    this.observacionCampo = '',
    this.tipoHallazgo = 'Plaga',
    this.mensajeError,
  });

  InspectorState copyWith({
    EstadoPermiso? permisoCamara,
    EstadoPermiso? permisoMicrofono,
    bool? grabandoAudio,
    bool? reproduciendoAudio,
    String? rutaFoto,
    String? rutaAudio,
    String? observacionCampo,
    String? tipoHallazgo,
    String? mensajeError,
    bool limpiarError = false,
  }) {
    return InspectorState(
      permisoCamara: permisoCamara ?? this.permisoCamara,
      permisoMicrofono: permisoMicrofono ?? this.permisoMicrofono,
      grabandoAudio: grabandoAudio ?? this.grabandoAudio,
      reproduciendoAudio: reproduciendoAudio ?? this.reproduciendoAudio,
      rutaFoto: rutaFoto ?? this.rutaFoto,
      rutaAudio: rutaAudio ?? this.rutaAudio,
      observacionCampo: observacionCampo ?? this.observacionCampo,
      tipoHallazgo: tipoHallazgo ?? this.tipoHallazgo,
      mensajeError: limpiarError ? null : (mensajeError ?? this.mensajeError),
    );
  }
}
