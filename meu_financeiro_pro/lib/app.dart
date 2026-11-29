import 'package:material_ui/material_ui.dart';
import 'navigation.dart';

class MeuFinanceiroApp extends StatelessWidget {
  const MeuFinanceiroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Meu Financeiro PRO',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF071A2D),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087CF0), brightness: Brightness.dark),
      cardTheme: CardThemeData(
        color: const Color(0xFF102943),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    home: const AppShell(),
  );
}
