import 'package:flutter/material.dart';

class Registration extends StatefulWidget {
  const Registration({super.key});

  @override
  State<Registration> createState() => _RegistrationState();
}

class _RegistrationState extends State<Registration> {
  static const Color primaryColor = Color(0xFFC9004A);
  static const Color secondaryColor = Color(0xFFFFDF3F);

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final Map _customControllers = {};
  final Map _customBoolValues = {};

  bool _initializedFromArgs = false;
  String _eventTitle = 'Événement Communautaire Olay';
  String _eventMeta = '18 Déc. 2026 • Salle Principale';
  String? _eventImageUrl;
  String _selectedTier = 'Gratuit';

  final List _ticketTiers = const [
    {
      'id': 'Gratuit',
      'label': 'Gratuit',
      'price': '0 MAD',
      'isPaid': false,
      'desc': 'Accès standard aux conférences',
    },
    {
      'id': 'Payant',
      'label': 'Standard Payant',
      'price': '150 MAD',
      'isPaid': true,
      'desc': 'Accès complet + pack de bienvenue',
    },
    {
      'id': 'VIP',
      'label': 'Pass VIP',
      'price': '350 MAD',
      'isPaid': true,
      'desc': 'Premier rang + accès networking VIP',
    },
  ];

  List _customFields = [
    {
      'id': 'role_or_note',
      'label': 'Session préférée / Note particulière',
      'hint': 'Ex : Atelier du matin, besoin d’accessibilité...',
      'type': 'text',
      'required': false,
    },
    {
      'id': 'newsletter',
      'label': 'Recevoir les actualités de cet événement',
      'type': 'checkbox',
      'required': false,
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromArgs) return;
    _initializedFromArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final title = args['eventTitle'];
      if (title is String && title.isNotEmpty) {
        _eventTitle = title;
      }
      final meta = args['eventMeta'];
      if (meta is String && meta.isNotEmpty) {
        _eventMeta = meta;
      }
      final imageUrl = args['eventImageUrl'];
      if (imageUrl is String && imageUrl.isNotEmpty) {
        _eventImageUrl = imageUrl;
      }
      final rawFields = args['customFields'];
      if (rawFields is List) {
        _customFields = List.from(rawFields);
      }
    }

    _setupCustomFieldState();
  }

  void _setupCustomFieldState() {
    for (final controller in _customControllers.values) {
      if (controller is TextEditingController) {
        controller.dispose();
      }
    }
    _customControllers.clear();
    _customBoolValues.clear();

    for (final rawItem in _customFields) {
      if (rawItem is! Map) continue;
      final field = Map.from(rawItem);
      final id = (field['id'] ?? field['label'] ?? '').toString();
      final type = (field['type'] ?? 'text').toString();
      if (id.isEmpty) continue;

      if (type == 'checkbox') {
        _customBoolValues[id] = field['defaultValue'] == true;
      } else {
        _customControllers[id] = TextEditingController(
          text: (field['defaultValue'] ?? '').toString(),
        );
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (final controller in _customControllers.values) {
      if (controller is TextEditingController) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Map _currentTierData() {
    for (final item in _ticketTiers) {
      if (item is Map && item['id'] == _selectedTier) {
        return item;
      }
    }
    return _ticketTiers.first as Map;
  }

  void _goToTicket({String? paymentMethod}) {
    final customAnswers = {};
    _customControllers.forEach((key, ctrl) {
      if (ctrl is TextEditingController) {
        customAnswers[key] = ctrl.text.trim();
      }
    });
    _customBoolValues.forEach((key, val) {
      customAnswers[key] = val;
    });

    final tier = _currentTierData();

    Navigator.pushNamed(
      context,
      '/ticket',
      arguments: {
        'eventTitle': _eventTitle,
        'eventMeta': _eventMeta,
        'attendeeName': _fullNameController.text.trim(),
        'attendeeEmail': _emailController.text.trim(),
        'ticketTier': tier['label'],
        'ticketPrice': tier['price'],
        'paymentMethod': paymentMethod ?? 'Gratuit',
        'customAnswers': customAnswers,
      },
    );
  }

  Future<void> _showPaymentPopup() async {
    final paymentFormKey = GlobalKey<FormState>();
    final cardHolderController = TextEditingController(
      text: _fullNameController.text.trim(),
    );
    final cardNumberController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    final tier = _currentTierData();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Form(
            key: paymentFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Paiement du billet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: secondaryColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${tier['label']} • ${tier['price']}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: cardHolderController,
                    decoration: InputDecoration(
                      labelText: 'Nom sur la carte *',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: primaryColor,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cardNumberController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Numéro de carte *',
                      hintText: '0000 0000 0000 0000',
                      prefixIcon: const Icon(
                        Icons.credit_card,
                        color: primaryColor,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(' ', '');
                      if (digits.length < 12) {
                        return 'Numéro de carte invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: expiryController,
                          keyboardType: TextInputType.datetime,
                          decoration: InputDecoration(
                            labelText: 'Expiration *',
                            hintText: 'MM/AA',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Requis'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: cvvController,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'CVV *',
                            hintText: '123',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Requis'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!paymentFormKey.currentState!.validate()) return;
                        Navigator.pop(sheetContext);
                        _goToTicket(paymentMethod: 'Carte bancaire');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Payer ${tier['price']} et obtenir le billet',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.lock_outline,
                            color: secondaryColor,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    cardHolderController.dispose();
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    if (_currentTierData()['isPaid'] == true) {
      _showPaymentPopup();
    } else {
      _goToTicket();
    }
  }

  Widget _buildEventHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_eventImageUrl != null)
              Image.network(
                _eventImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildFallbackBanner(),
              )
            else
              _buildFallbackBanner(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: secondaryColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'INSCRIPTION',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.image_outlined,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _eventTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _eventMeta,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1F1B24),
            Color(0xFF3A1C32),
            Color(0xFF2B2D42),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.event_available_rounded,
          size: 72,
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
    );
  }

  Widget _buildTierSelector() {
    final tierWidgets = <Widget>[
      const Text(
        'Catégorie du billet',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
    ];

    for (final rawTier in _ticketTiers) {
      if (rawTier is! Map) continue;
      final id = (rawTier['id'] ?? '').toString();
      final isSelected = _selectedTier == id;

      tierWidgets.add(
        GestureDetector(
          onTap: () => setState(() => _selectedTier = id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? primaryColor.withValues(alpha: 0.06)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? primaryColor : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: isSelected ? primaryColor : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (rawTier['label'] ?? '').toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (rawTier['desc'] ?? '').toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? secondaryColor : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    (rawTier['price'] ?? '').toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: tierWidgets,
    );
  }

  Widget _buildCustomField(Object? rawItem) {
    if (rawItem is! Map) return const SizedBox.shrink();
    final field = Map.from(rawItem);
    final id = (field['id'] ?? field['label'] ?? '').toString();
    final label = (field['label'] ?? 'Champ personnalisé').toString();
    final hint = (field['hint'] ?? '').toString();
    final type = (field['type'] ?? 'text').toString();
    final isRequired = field['required'] == true;

    if (id.isEmpty) return const SizedBox.shrink();

    if (type == 'checkbox') {
      final current = _customBoolValues[id] == true;
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: CheckboxListTile(
          value: current,
          activeColor: primaryColor,
          title: Text(
            isRequired ? '$label *' : label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          onChanged: (val) {
            setState(() => _customBoolValues[id] = val ?? false);
          },
        ),
      );
    }

    final existing = _customControllers[id];
    final controller = existing is TextEditingController
        ? existing
        : (_customControllers[id] = TextEditingController());

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: type == 'multiline' ? 3 : 1,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          hintText: hint.isEmpty ? null : hint,
          filled: true,
          fillColor: Colors.grey.shade50,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return '$label est obligatoire';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = _currentTierData()['isPaid'] == true;

    final customFieldWidgets = <Widget>[];
    for (final item in _customFields) {
      customFieldWidgets.add(_buildCustomField(item));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Inscription à l’événement'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildEventHeader(),
              const SizedBox(height: 22),
              _buildTierSelector(),
              const SizedBox(height: 16),
              const Text(
                'Informations du participant',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fullNameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Nom complet *',
                  prefixIcon: const Icon(Icons.person_outline, color: primaryColor),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir votre nom complet';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Adresse e-mail *',
                  prefixIcon: const Icon(Icons.email_outlined, color: primaryColor),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty || !text.contains('@')) {
                    return 'Veuillez saisir une adresse e-mail valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone',
                  prefixIcon: const Icon(Icons.phone_outlined, color: primaryColor),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_customFields.isNotEmpty) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Questions de l’organisateur',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: secondaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Formulaire',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...customFieldWidgets,
              ],
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isPaid
                            ? 'Continuer vers le paiement'
                            : 'Confirmer et obtenir le billet',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isPaid
                            ? Icons.payment_outlined
                            : Icons.confirmation_number_outlined,
                        color: secondaryColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}