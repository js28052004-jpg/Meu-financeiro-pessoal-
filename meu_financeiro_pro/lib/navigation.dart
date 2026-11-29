import 'central_financeira/central_financeira_screen.dart';
import 'pagamentos/payment_hub_screen.dart';
import 'package:material_ui/material_ui.dart';

enum Destination {
  home('Home', Icons.home_rounded, 'Painel geral da vida financeira.'),
  contas('Contas', Icons.account_balance_wallet_rounded, 'Contas bancárias, saldos e movimentações.'),
  gastos('Gastos', Icons.pie_chart_rounded, 'Categorias, extrato e limites de despesas.'),
  cartoes('Cartões', Icons.credit_card_rounded, 'Cartões, faturas, parcelas e limites.'),
  investimentos('Investimentos', Icons.trending_up_rounded, 'Carteira, rentabilidade, risco e liquidez.'),
  metas('Metas', Icons.track_changes_rounded, 'Objetivos, reserva de emergência e conquistas.'),
  planejamento('Planejamento', Icons.calendar_month_rounded, 'Orçamento, projeções e simulações.'),
  patrimonio('Patrimônio', Icons.domain_rounded, 'Ativos, passivos e patrimônio líquido.'),
  relatorios('Relatórios PRO', Icons.analytics_rounded, 'Histórico, gráficos e exportações.'),
  comparar('Comparar', Icons.compare_arrows_rounded, 'Comparação de bancos, cartões e investimentos.'),
  central('Central Financeira', Icons.account_balance_rounded, 'Instituições, contas e sincronização.'),
  pagamentos('Pagamentos', Icons.payments_rounded, 'Pix, contas e transferências.'),
  mais('Mais', Icons.grid_view_rounded, 'Perfil, segurança, notificações e configurações.');

  const Destination(this.label, this.icon, this.description);
  final String label;
  final IconData icon;
  final String description;

  static const mobile = [home, contas, gastos, cartoes, mais];
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  Destination selected = Destination.home;

  void select(Destination value) => setState(() => selected = value);

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, size) {
    final wide = size.maxWidth >= 850;
    final page = switch (selected) {
      Destination.mais => MoreScreen(onSelect: select),
      Destination.central => const CentralFinanceiraScreen(),
      Destination.pagamentos => PaymentHubScreen(onChoose: (kind) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          'Operação ${kind.name} em modo demonstrativo. Nenhum dinheiro foi movimentado.')));
      }),
      _ => DestinationPage(destination: selected),
    };

    if (wide) {
      return Scaffold(body: Row(children: [
        NavigationRail(
          extended: size.maxWidth >= 1150,
          selectedIndex: Destination.values.indexOf(selected),
          onDestinationSelected: (i) => select(Destination.values[i]),
          labelType: size.maxWidth >= 1150 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          destinations: Destination.values.map((d) => NavigationRailDestination(
            icon: Icon(d.icon), label: Text(d.label),
          )).toList(),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: page),
      ]));
    }

    final mobileSelected = Destination.mobile.contains(selected) ? selected : Destination.mais;
    return Scaffold(
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: Destination.mobile.indexOf(mobileSelected),
        onDestinationSelected: (i) => select(Destination.mobile[i]),
        destinations: Destination.mobile.map((d) => NavigationDestination(
          icon: Icon(d.icon), label: d.label,
        )).toList(),
      ),
    );
  });
}

class DestinationPage extends StatelessWidget {
  const DestinationPage({super.key, required this.destination});
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final home = destination == Destination.home;
    return Scaffold(
      appBar: AppBar(title: Text('Meu Financeiro PRO · ${destination.label}')),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(home ? 'Olá! Sua vida financeira em equilíbrio.' : destination.label,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(destination.description, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 18),
            if (home) ...[
              const MetricCard(title: 'Saldo disponível', value: 'R\$ 4.850,00',
                note: 'Demonstração · dados fictícios', color: Color(0xFF087CF0), icon: Icons.wallet),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, c) {
                final count = c.maxWidth > 650 ? 3 : 1;
                return GridView.count(
                  crossAxisCount: count, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                  childAspectRatio: count == 1 ? 3.2 : 2,
                  children: const [
                    MetricCard(title: 'Receitas', value: 'R\$ 6.500,00', note: 'Dinheiro que entrou · fictício', color: Color(0xFF16A34A), icon: Icons.arrow_downward),
                    MetricCard(title: 'Despesas', value: 'R\$ 2.150,00', note: 'Dinheiro que saiu · fictício', color: Color(0xFFDC2626), icon: Icons.arrow_upward),
                    MetricCard(title: 'Contas a pagar', value: 'R\$ 650,00', note: 'Pendências · fictício', color: Color(0xFFEA7A18), icon: Icons.event),
                  ],
                );
              }),
            ] else
              MetricCard(title: 'Área ${destination.label}', value: 'Estrutura visual criada',
                note: 'Próxima etapa: conectar dados e operações reais.',
                color: const Color(0xFF087CF0), icon: destination.icon),
          ]),
        )),
      )),
    );
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.onSelect});
  final ValueChanged<Destination> onSelect;

  @override
  Widget build(BuildContext context) {
    const extras = [Destination.central, Destination.pagamentos, Destination.investimentos, Destination.metas, Destination.planejamento,
      Destination.patrimonio, Destination.relatorios, Destination.comparar];
    return Scaffold(
      appBar: AppBar(title: const Text('Mais recursos')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Explore seu financeiro', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Acesse os módulos adicionais do Meu Financeiro PRO.', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        ...extras.map((d) => Card(child: ListTile(
          leading: Icon(d.icon, color: Colors.lightBlueAccent),
          title: Text(d.label), subtitle: Text(d.description),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onSelect(d),
        ))),
        const Card(child: ListTile(
          leading: Icon(Icons.security, color: Colors.lightGreenAccent),
          title: Text('Perfil e segurança'),
          subtitle: Text('Área demonstrativa; autenticação ainda não conectada.'),
        )),
      ]),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.note,
    required this.color,
    required this.icon,
  });

  final String title;
  final String value;
  final String note;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.18),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
