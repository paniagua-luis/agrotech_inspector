import 'package:material_ui/material_ui.dart';

import 'ui/inspector_screen.dart';

void main() {
  runApp(const AgroCampoApp());
}

class AgroCampoApp extends StatelessWidget {
  const AgroCampoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroCampo Inspector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const InspectorScreen(),
    );
  }
}
