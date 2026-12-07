import 'package:flutter/material.dart';
import '../widgets/qr_ticket.dart';

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  static const Color primaryColor = Color(0xFFC9004A);
  static const Color secondaryColor = Color(0xFFFFDF3F);

  bool _initialized = false;
  String _eventTitle = 'Événement Communautaire Olay';
  String _eventMeta = '18 Déc. 2026 • Salle Principale';
  String _attendeeName = 'Salma Test';
  String _attendeeEmail = 'salma@exemple.com';
  String _ticketTier = 'Gratuit';
  String _ticketPrice = '0 MAD';
  String _paymentMethod = 'Gratuit';
  late String _ticketCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final title = args['eventTitle'];
      if (title is String && title.isNotEmpty) _eventTitle = title;

      final meta = args['eventMeta'];
      if (meta is String && meta.isNotEmpty) _eventMeta = meta;

      final name = args['attendeeName'];
      if (name is String && name.isNotEmpty) _attendeeName = name;

      final email = args['attendeeEmail'];
      if (email is String && email.isNotEmpty) _attendeeEmail = email;

      final tier = args['ticketTier'];
      if (tier is String && tier.isNotEmpty) _ticketTier = tier;

      final price = args['ticketPrice'];
      if (price is String && price.isNotEmpty) _ticketPrice = price;

      final method = args['paymentMethod'];
      if (method is String && method.isNotEmpty) _paymentMethod = method;
    }

    final suffix = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    _ticketCode = 'OLAY-$suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Mon Billet'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: secondaryColor.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: secondaryColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: primaryColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Inscription confirmée • Mode : $_paymentMethod',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            QrTicket(
              eventTitle: _eventTitle,
              eventMeta: _eventMeta,
              attendeeName: _attendeeName,
              attendeeEmail: _attendeeEmail,
              ticketCode: _ticketCode,
              ticketTier: _ticketTier,
              ticketPrice: _ticketPrice,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/history'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.history, color: secondaryColor),
                label: const Text(
                  'Voir l’historique des billets',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}