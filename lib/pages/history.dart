import 'package:flutter/material.dart';
import '../widgets/qr_ticket.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const Color primaryColor = Color(0xFFC9004A);
  static const Color secondaryColor = Color(0xFFFFDF3F);

  final TextEditingController _searchController = TextEditingController();
  bool _initializedFromArgs = false;
  String _searchQuery = '';

  final List _tickets = [
    {
      'code': 'OLAY-849201',
      'eventTitle': 'Forum Tech & IA Olay',
      'eventMeta': '18 Déc. 2026 • Salle Principale',
      'attendeeName': 'Salma Bennani',
      'attendeeEmail': 'salma.bennani@exemple.com',
      'ticketTier': 'Pass VIP',
      'ticketPrice': '350 MAD',
      'status': 'BILLET VALIDE',
    },
    {
      'code': 'OLAY-731509',
      'eventTitle': 'Rencontre Créateurs & Design',
      'eventMeta': '04 Jan. 2027 • Espace Studio',
      'attendeeName': 'Youssef El Amrani',
      'attendeeEmail': 'youssef.elamrani@exemple.com',
      'ticketTier': 'Standard Payant',
      'ticketPrice': '150 MAD',
      'status': 'BILLET VALIDE',
    },
    {
      'code': 'OLAY-612048',
      'eventTitle': 'Atelier Communautaire Flutter',
      'eventMeta': '22 Jan. 2027 • Amphithéâtre B',
      'attendeeName': 'Salma Bennani',
      'attendeeEmail': 'salma.bennani@exemple.com',
      'ticketTier': 'Gratuit',
      'ticketPrice': '0 MAD',
      'status': 'UTILISÉ',
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromArgs) return;
    _initializedFromArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final code = (args['ticketCode'] ?? '').toString().trim();
      final title = (args['eventTitle'] ?? '').toString().trim();
      if (code.isNotEmpty && title.isNotEmpty) {
        final alreadyExists = _tickets.any(
          (item) => item is Map && item['code'] == code,
        );
        if (!alreadyExists) {
          _tickets.insert(0, {
            'code': code,
            'eventTitle': title,
            'eventMeta': (args['eventMeta'] ?? 'Date à confirmer').toString(),
            'attendeeName': (args['attendeeName'] ?? 'Participant').toString(),
            'attendeeEmail': (args['attendeeEmail'] ?? '').toString(),
            'ticketTier': (args['ticketTier'] ?? 'Gratuit').toString(),
            'ticketPrice': (args['ticketPrice'] ?? '0 MAD').toString(),
            'status': 'BILLET VALIDE',
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTicketPreview(Map ticket) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrTicket(
                  eventTitle: (ticket['eventTitle'] ?? '').toString(),
                  eventMeta: (ticket['eventMeta'] ?? '').toString(),
                  attendeeName: (ticket['attendeeName'] ?? '').toString(),
                  attendeeEmail: (ticket['attendeeEmail'] ?? '').toString(),
                  ticketCode: (ticket['code'] ?? '').toString(),
                  ticketTier: (ticket['ticketTier'] ?? 'Gratuit').toString(),
                  ticketPrice: (ticket['ticketPrice'] ?? '0 MAD').toString(),
                  statusLabel: (ticket['status'] ?? 'BILLET VALIDE').toString(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Fermer l’aperçu',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List _filteredTickets() {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _tickets;

    final results = [];
    for (final item in _tickets) {
      if (item is! Map) continue;
      final title = (item['eventTitle'] ?? '').toString().toLowerCase();
      final code = (item['code'] ?? '').toString().toLowerCase();
      final name = (item['attendeeName'] ?? '').toString().toLowerCase();
      if (title.contains(q) || code.contains(q) || name.contains(q)) {
        results.add(item);
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final visibleTickets = _filteredTickets();

    final cardWidgets = <Widget>[];
    for (final rawItem in visibleTickets) {
      if (rawItem is! Map) continue;
      final code = (rawItem['code'] ?? '').toString();
      final title = (rawItem['eventTitle'] ?? '').toString();
      final meta = (rawItem['eventMeta'] ?? '').toString();
      final tier = (rawItem['ticketTier'] ?? 'Gratuit').toString();
      final price = (rawItem['ticketPrice'] ?? '0 MAD').toString();
      final status = (rawItem['status'] ?? 'BILLET VALIDE').toString();
      final isUsed = status == 'UTILISÉ';

      cardWidgets.add(
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openTicketPreview(rawItem),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.confirmation_number_outlined,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              meta,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isUsed ? Colors.grey.shade200 : secondaryColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isUsed ? Colors.grey.shade700 : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        code,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        '$tier • $price',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Historique des billets'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Rechercher par événement, code ou nom...',
                prefixIcon: const Icon(Icons.search, color: primaryColor),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: primaryColor, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (cardWidgets.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.confirmation_number_outlined,
                      size: 44,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Aucun billet trouvé',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Essaie un autre mot-clé ou inscris-toi à un événement.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...cardWidgets,
          ],
        ),
      ),
    );
  }
}