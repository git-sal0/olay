import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrTicket extends StatelessWidget {
  static const Color primaryColor = Color(0xFFC9004A);
  static const Color secondaryColor = Color(0xFFFFDF3F);

  final String eventTitle;
  final String eventMeta;
  final String attendeeName;
  final String attendeeEmail;
  final String ticketCode;
  final String ticketTier;
  final String ticketPrice;
  final String statusLabel;

  const QrTicket({
    super.key,
    required this.eventTitle,
    required this.eventMeta,
    required this.attendeeName,
    required this.attendeeEmail,
    required this.ticketCode,
    this.ticketTier = 'Gratuit',
    this.ticketPrice = '0 MAD',
    this.statusLabel = 'BILLET VALIDE',
  });

  static const Gradient _olayGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC9004A),
      Color(0xFFFFDF3F),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final qrPayload =
        'OLAY|CODE:$ticketCode|NOM:$attendeeName|EMAIL:$attendeeEmail|CATEGORIE:$ticketTier|EVENEMENT:$eventTitle';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eventTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        eventMeta,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: secondaryColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    statusLabel,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 184,
                        height: 184,
                        child: ShaderMask(
                          shaderCallback: (bounds) => _olayGradient.createShader(bounds),
                          blendMode: BlendMode.srcIn,
                          child: QrImageView(
                            data: qrPayload,
                            version: QrVersions.auto,
                            errorCorrectionLevel: QrErrorCorrectLevel.H,
                            size: 184,
                            backgroundColor: Colors.transparent,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.white,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // Même raton laveur mais légèrement plus grand en overlay blanc
                      IgnorePointer(
                        child: SizedBox(
                          width: 50,
                          height: 50,
                          child: ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 1),
                                Colors.white.withValues(alpha: 1),
                              ],
                            ).createShader(bounds),
                            blendMode: BlendMode.srcIn,
                            child: Center(
                              child: Text(
                                '🦝',
                                style: TextStyle(
                                  fontSize: 40,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Raton laveur principal avec le dégradé #C9004A -> #FFDF3F
                      IgnorePointer(
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: ShaderMask(
                            shaderCallback: (bounds) => _olayGradient.createShader(bounds),
                            blendMode: BlendMode.srcIn,
                            child: const Center(
                              child: Text(
                                '🦝',
                                style: TextStyle(fontSize: 30),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ticketCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Participant', style: TextStyle(color: Colors.grey)),
                    Text(
                      attendeeName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('E-mail', style: TextStyle(color: Colors.grey)),
                    Text(
                      attendeeEmail,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Catégorie', style: TextStyle(color: Colors.grey)),
                    Text(
                      '$ticketTier ($ticketPrice)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: primaryColor,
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
}