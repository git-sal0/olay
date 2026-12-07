
import 'dart:io';
import 'package:flutter/material.dart';
import 'create_event.dart';

class Organize extends StatefulWidget {
  const Organize({super.key});

  @override
  State<Organize> createState() => _OrganizeState();
}

class _OrganizeState extends State<Organize> {
  static const Color pink = Color(0xFFC90050);
  static const Color yellow = Color(0xFFFFD447);
  static const Color dark = Color(0xFF19151A);
  static const Color background = Color(0xFFFFF5F8);

  final List<Map<String, dynamic>> events = [
    {
      'title': 'Festival de musique',
      'city': 'Agadir',
      'date': '15/12/2026 à 18:00',
      'price': '100 DH',
      'payment': 'Payant',
      'places': '50',
      'participants': 0,
      'category': 'Musique',
      'description': 'Un festival de musique et de découverte.',
      'imagePath': '',
      'questions': <Map<String, dynamic>>[],
    },
    {
      'title': 'Conférence universitaire',
      'city': 'Casablanca',
      'date': '20/12/2026 à 09:00',
      'price': 'Gratuit',
      'payment': 'Gratuit',
      'places': '80',
      'participants': 0,
      'category': 'Conférence',
      'description': 'Une rencontre autour de l’innovation.',
      'imagePath': '',
      'questions': <Map<String, dynamic>>[],
    },
  ];

  Future<void> addEvent() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEventPage()),
    );

    if (result != null && mounted) {
      setState(() {
        result['participants'] ??= 0;
        events.add(result);
      });
    }
  }

  Future<void> editEvent(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEventPage(
          eventToEdit: Map<String, dynamic>.from(events[index]),
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        result['participants'] ??= events[index]['participants'] ?? 0;
        events[index] = result;
      });
    }
  }

  Future<void> deleteEvent(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Supprimer l’événement ?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer "${events[index]['title']}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => events.removeAt(index));
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalParticipants = events.fold<int>(
      0,
      (sum, event) =>
          sum + (int.tryParse('${event['participants'] ?? 0}') ?? 0),
    );

    return Scaffold(
      backgroundColor: background,

      // Barre supérieure
      appBar: AppBar(
        backgroundColor: pink,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Organisation',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
          children: [
            // Header noir
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: dark,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    top: -12,
                    child: Icon(
                      Icons.event_available_rounded,
                      size: 115,
                      color: Colors.white.withValues(alpha: 0.09),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: yellow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'ESPACE ORGANISATEUR',
                          style: TextStyle(
                            color: dark,
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 17),
                      const Text(
                        'Organisez vos événements',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Gérez vos événements et suivez vos activités '
                        'facilement avec Olay.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: yellow,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${events.length} événement(s) dans votre espace',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 27),

            // Statistics
            _sectionTitle('Vue d’ensemble', 'Vos statistiques'),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: 'Événements',
                    value: '${events.length}',
                    icon: Icons.calendar_month_rounded,
                    color: pink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: 'Participants',
                    value: '$totalParticipants',
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFFD99B00),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Create event button
            SizedBox(
              height: 57,
              child: ElevatedButton(
                onPressed: addEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: pink.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline_rounded, size: 21),
                    SizedBox(width: 10),
                    Text(
                      'Créer un événement',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 29),

            // Events section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle('Mes événements', 'Gérez vos publications'),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE2EC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${events.length}',
                    style: const TextStyle(
                      color: pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            if (events.isEmpty)
              _emptyState()
            else
              ...List.generate(events.length, (index) {
                return _eventCard(events[index], index);
              }),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: dark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // Dashboard cards - taille réduite
  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFF1E5EA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(Map<String, dynamic> event, int index) {
    final imagePath = event['imagePath']?.toString() ?? '';
    final hasImage =
        imagePath.isNotEmpty && File(imagePath).existsSync();

    final isFree = event['payment'] == 'Gratuit' ||
        event['price'] == 'Gratuit';

    final questionCount =
        (event['questions'] as List?)?.length ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFF1E5EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              if (hasImage)
                Image.file(
                  File(imagePath),
                  height: 165,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              else
                Container(
                  height: 130,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFFE2EC),
                        Color(0xFFFFF1F5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.event_available_rounded,
                      color: pink,
                      size: 48,
                    ),
                  ),
                ),
              Positioned(
                top: 13,
                left: 13,
                child: _pill(
                  '${event['category'] ?? 'Événement'}',
                  background: Colors.white,
                  foreground: pink,
                ),
              ),
              Positioned(
                top: 13,
                right: 13,
                child: _pill(
                  isFree ? 'Gratuit' : '${event['price']}',
                  background: isFree ? yellow : Colors.white,
                  foreground: dark,
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event['title'] ?? 'Sans titre'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 13),

                _eventInfo(
                  Icons.location_on_outlined,
                  '${event['city'] ?? 'Ville non précisée'}',
                ),
                _eventInfo(
                  Icons.calendar_month_outlined,
                  '${event['date'] ?? 'Date non précisée'}',
                ),
                _eventInfo(
                  Icons.people_outline_rounded,
                  '${event['places'] ?? '0'} places disponibles',
                ),

                if (questionCount > 0)
                  _eventInfo(
                    Icons.assignment_outlined,
                    '$questionCount question(s) personnalisée(s)',
                  ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1E5EA)),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => editEvent(index),
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 17,
                        ),
                        label: const Text('Modifier'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pink,
                          side: const BorderSide(
                            color: Color(0xFFEBC1D0),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        tooltip: 'Supprimer',
                        onPressed: () => deleteEvent(index),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: pink,
                          size: 21,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: pink, size: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(
    String text, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E5EA)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_busy_rounded,
            color: pink,
            size: 48,
          ),
          SizedBox(height: 14),
          Text(
            'Aucun événement pour le moment',
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Créez votre premier événement et commencez '
            'à partager vos activités avec Olay.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black45,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
