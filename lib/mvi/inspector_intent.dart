/// INTENTS (MVI): acciones posibles del técnico agroindustrial.
sealed class InspectorIntent {}

class VerificarYSolicitarPermisosIntent extends InspectorIntent {}

class AbrirAjustesSistemaIntent extends InspectorIntent {}

class CapturarFotoCampoIntent extends InspectorIntent {}

class IniciarGrabacionVozIntent extends InspectorIntent {}

class DetenerGrabacionVozIntent extends InspectorIntent {}

class ReproducirAudioIntent extends InspectorIntent {}

class LimpiarReporteIntent extends InspectorIntent {}

class ActualizarObservacionIntent extends InspectorIntent {
  final String texto;
  ActualizarObservacionIntent(this.texto);
}

class SeleccionarHallazgoIntent extends InspectorIntent {
  final String tipo;
  SeleccionarHallazgoIntent(this.tipo);
}
