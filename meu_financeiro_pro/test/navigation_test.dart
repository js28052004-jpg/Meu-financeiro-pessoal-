import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_financeiro_pro/app.dart';

void main() {
  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('abre na Home em celular', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const MeuFinanceiroApp());
    expect(find.text('Olá! Sua vida financeira em equilíbrio.'), findsOneWidget);
    expect(find.text('Saldo disponível'), findsOneWidget);
  });

  testWidgets('navega para Contas pela barra inferior', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const MeuFinanceiroApp());
    await tester.tap(find.text('Contas').last);
    await tester.pumpAndSettle();
    expect(find.text('Área Contas'), findsOneWidget);
  });

  testWidgets('abre Relatórios PRO pelo menu Mais', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const MeuFinanceiroApp());
    await tester.tap(find.text('Mais').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Relatórios PRO'),
      300,
    );
    await tester.tap(find.text('Relatórios PRO'));
    await tester.pumpAndSettle();
    expect(find.text('Área Relatórios PRO'), findsOneWidget);
  });

  testWidgets('tela larga exibe navegação lateral completa', (tester) async {
    await setSize(tester, const Size(1200, 900));
    await tester.pumpWidget(const MeuFinanceiroApp());
    expect(find.text('Relatórios PRO'), findsOneWidget);
    expect(find.text('Comparar'), findsOneWidget);
  });
}
