import 'package:material_ui/material_ui.dart';

import 'payment_models.dart';

class PaymentHubScreen extends StatelessWidget {
  const PaymentHubScreen({
    super.key,
    required this.onChoose,
  });

  final ValueChanged<PaymentKind> onChoose;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF071A2D);
    return Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        title: const Text('Pagamentos e transferências'),
        backgroundColor: navy,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Como deseja movimentar seu dinheiro?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Escolha uma operação. O aplicativo verificará se ela pode ser '
            'realizada aqui ou se será necessário abrir seu banco.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          _OperationTile(
            title: 'Pix',
            description: 'Enviar, receber, QR Code e histórico',
            icon: Icons.pix,
            color: const Color(0xFF16A34A),
            onTap: () => onChoose(PaymentKind.pix),
          ),
          _OperationTile(
            title: 'Pagar contas',
            description: 'Boleto, código de barras e contas cadastradas',
            icon: Icons.receipt_long,
            color: const Color(0xFFEA7A18),
            onTap: () => onChoose(PaymentKind.bill),
          ),
          _OperationTile(
            title: 'Transferir',
            description: 'Entre suas contas ou para outra instituição',
            icon: Icons.swap_horiz,
            color: const Color(0xFF087CF0),
            onTap: () => onChoose(PaymentKind.transfer),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: Colors.lightBlueAccent),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Antes de confirmar, confira o destinatário, o valor e a '
                      'conta de origem. Uma operação só será marcada como '
                      'concluída após confirmação confiável do banco ou provedor.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: .18),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(description),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
