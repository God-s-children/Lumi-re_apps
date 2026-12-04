import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const LumiereApp());
}

/// Application Lumière.
///
/// Squelette provisoire créé par LUM-004 ; la vraie structure (routes,
/// thème, localisation) arrive avec LUM-090.
class LumiereApp extends StatelessWidget {
  const LumiereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Lumière',
      home: Scaffold(body: Center(child: Text('Lumière'))),
    );
  }
}
