import 'package:agrotech_inspector/mvi/inspector_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el estado inicial es inmutable y por defecto desconocido', () {
    const s = InspectorState();
    expect(s.permisoCamara, EstadoPermiso.desconocido);
    expect(s.grabandoAudio, false);
    final s2 = s.copyWith(grabandoAudio: true);
    expect(s2.grabandoAudio, true);
    expect(s.grabandoAudio, false);
  });
}
