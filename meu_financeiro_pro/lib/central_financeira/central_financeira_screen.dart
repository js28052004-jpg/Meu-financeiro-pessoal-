import 'package:material_ui/material_ui.dart';

enum ConnectionStatus { connected, attention, expired, disconnected }

class BankConnection {
  const BankConnection({
    required this.name,
    required this.shortName,
    required this.balanceCents,
    required this.status,
    required this.lastSync,
    required this.consentUntil,
    required this.accounts,
    required this.transactions,
  });

  final String name;
  final String shortName;
  final int balanceCents;
  final ConnectionStatus status;
  final String lastSync;
  final String consentUntil;
  final int accounts;
  final int transactions;
}

class CentralFinanceiraScreen extends StatefulWidget {
  const CentralFinanceiraScreen({super.key});

  @override
  State<CentralFinanceiraScreen> createState() => _CentralFinanceiraScreenState();
}

class _CentralFinanceiraScreenState extends State<CentralFinanceiraScreen> {
  // Sample values only. Replace with repository/API data from the backend.
  final List<BankConnection> _banks = const [
    BankConnection(
      name: 'Nubank', shortName: 'NU', balanceCents: 485000,
      status: ConnectionStatus.connected, lastSync: 'Hoje, 09:42',
      consentUntil: '12/03/2027', accounts: 2, transactions: 38,
    ),
    BankConnection(
      name: 'Itaú', shortName: 'IT', balanceCents: 230000,
      status: ConnectionStatus.connected, lastSync: 'Hoje, 08:15',
      consentUntil: '05/02/2027', accounts: 1, transactions: 21,
    ),
    BankConnection(
      name: 'Banco do Brasil', shortName: 'BB', balanceCents: 175000,
      status: ConnectionStatus.attention, lastSync: 'Ontem, 18:30',
      consentUntil: 'Renovar em breve', accounts: 1, transactions: 16,
    ),
    BankConnection(
      name: 'Caixa', shortName: 'CX', balanceCents: 320000,
      status: ConnectionStatus.expired, lastSync: '15/11/2026',
      consentUntil: 'Consentimento expirado', accounts: 1, transactions: 0,
    ),
  ];

  String _formatMoney(int cents) {
    final value = (cents / 100).toStringAsFixed(2).replaceAll('.', ',');
    final parts = value.split(',');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'R\$ $whole,${parts[1]}';
  }

  int get _consolidatedBalance => _banks
      .where((bank) => bank.status == ConnectionStatus.connected ||
          bank.status == ConnectionStatus.attention)
      .fold(0, (sum, bank) => sum + bank.balanceCents);

  int get _connectedCount => _banks
      .where((bank) => bank.status == ConnectionStatus.connected ||
          bank.status == ConnectionStatus.attention)
      .length;

  Color _statusColor(ConnectionStatus status) => switch (status) {
        ConnectionStatus.connected => const Color(0xFF16A34A),
        ConnectionStatus.attention => const Color(0xFFEA7A18),
        ConnectionStatus.expired => const Color(0xFFDC2626),
        ConnectionStatus.disconnected => Colors.grey,
      };

  String _statusText(ConnectionStatus status) => switch (status) {
        ConnectionStatus.connected => 'Conectado',
        ConnectionStatus.attention => 'Atenção: sincronização',
        ConnectionStatus.expired => 'Consentimento expirado',
        ConnectionStatus.disconnected => 'Desconectado',
      };

  Future<void> _showConsent(BankConnection bank) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Consentimento · ${bank.name}'),
        content: const Text(
          'Na versão integrada, você será direcionado ao ambiente oficial '
          'da instituição ou do provedor para autenticar e autorizar o '
          'compartilhamento. O Meu Financeiro PRO não solicita nem armazena '
          'sua senha bancária. Esta tela é uma demonstração e não cria '
          'consentimento real.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _showConnectOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Adicionar instituição',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Na integração real, a lista será fornecida pelo parceiro '
                'Open Finance e filtrada pelas instituições e produtos '
                'disponíveis para o cliente.',
              ),
              const SizedBox(height: 16),
              for (final name in ['Nubank', 'Itaú', 'Banco do Brasil', 'Caixa', 'Outra instituição'])
                ListTile(
                  leading: const Icon(Icons.account_balance),
                  title: Text(name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(
                        '$name: conexão real depende da integração com o provedor.',
                      )),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Central Financeira'),
        actions: [
          IconButton(
            tooltip: 'Adicionar instituição',
            onPressed: _showConnectOptions,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Todos os seus bancos em um só lugar',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Consulte contas conectadas, permissões e atualização dos dados.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: Colors.lightBlueAccent),
                        SizedBox(width: 8),
                        Text('Saldo consolidado elegível'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatMoney(_consolidatedBalance),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.lightBlueAccent,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_connectedCount instituições com dados disponíveis · valores fictícios',
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'O total considera apenas as conexões com dados demonstrativos disponíveis. '
                      'Saldos de cartões, limites de crédito e investimentos são apresentados separadamente.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _smallMetric('Instituições', '${_banks.length}', Icons.account_balance)),
                const SizedBox(width: 10),
                Expanded(child: _smallMetric('Contas', '${_banks.fold<int>(0, (s, b) => s + b.accounts)}', Icons.wallet)),
                const SizedBox(width: 10),
                Expanded(child: _smallMetric('Movimentações', '${_banks.fold<int>(0, (s, b) => s + b.transactions)}', Icons.receipt_long)),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Minhas instituições',
                    style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: _showConnectOptions,
                  icon: const Icon(Icons.add),
                  label: const Text('Conectar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._banks.map(_bankCard),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.copy_all, color: Colors.lightGreenAccent),
                        SizedBox(width: 8),
                        Text('Prevenção de duplicidades',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Cada movimentação importada será identificada por instituição, '
                      'conta de origem e identificador externo. Quando o banco não '
                      'fornecer um identificador estável, aplicaremos conciliação '
                      'adicional por data, valor, moeda e descrição normalizada, '
                      'sem excluir automaticamente registros ambíguos.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Privacidade: você controla os consentimentos e pode revogá-los. '
              'A conexão real ocorrerá no ambiente oficial do banco/provedor, '
              'nunca por compartilhamento da sua senha com este aplicativo.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallMetric(String title, String value, IconData icon) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: Colors.lightBlueAccent),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
        ),
      );

  Widget _bankCard(BankConnection bank) {
    final color = _statusColor(bank.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: .08),
                  child: Text(bank.shortName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bank.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(_statusText(bank.status),
                                style: TextStyle(color: color, fontSize: 12)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatMoney(bank.balanceCents),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 22),
            _detailRow('Última sincronização', bank.lastSync),
            const SizedBox(height: 5),
            _detailRow('Consentimento', bank.consentUntil),
            const SizedBox(height: 5),
            _detailRow('Contas / movimentações',
                '${bank.accounts} / ${bank.transactions}'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showConsent(bank),
                    icon: const Icon(Icons.verified_user_outlined, size: 16),
                    label: const Text('Consentimento'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sincronização real depende do provedor Open Finance.'),
                      ),
                    ),
                    icon: const Icon(Icons.sync, size: 16),
                    label: const Text('Sincronizar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12))),
          const SizedBox(width: 8),
          Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
        ],
      );
}
