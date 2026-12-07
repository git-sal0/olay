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

  final Map<String, TextEditingController> _customControllers = {};
  final Map<String, bool> _customBoolValues = {};

  bool _initializedFromArgs = false;
  String _eventTitle = 'Olay Community Showcase';
  String _eventMeta = 'Dec 18, 2026 - Main Hall';
  List _customFields = [
    {
      'id': 'role_or_note',
      'label': 'Preferred Session / Special Note',
      'hint': 'e.g. Morning workshop, accessibility needs...',
      'type': 'text',
      'required': false,
    },
    {
      'id': 'newsletter',
      'label': 'Receive updates about this event',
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
      final rawFields = args['customFields'];
      if (rawFields is List) {
        _customFields = List.from(rawFields);
      }
    }

    _setupCustomFieldState();
  }

  void _setupCustomFieldState() {
    for (final controller in _customControllers.values) {
      controller.dispose();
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
      controller.dispose();
    }
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final customAnswers = <String, dynamic>{};
    for (final entry in _customControllers.entries) {
      customAnswers[entry.key] = entry.value.text.trim();
    }
    for (final entry in _customBoolValues.entries) {
      customAnswers[entry.key] = entry.value;
    }

    Navigator.pushNamed(
      context,
      '/ticket',
      arguments: {
        'eventTitle': _eventTitle,
        'eventMeta': _eventMeta,
        'attendeeName': _fullNameController.text.trim(),
        'attendeeEmail': _emailController.text.trim(),
        'customAnswers': customAnswers,
      },
    );
  }

  Widget _buildCustomField(Object? rawItem) {
    if (rawItem is! Map) return const SizedBox.shrink();
    final field = Map.from(rawItem);
    final id = (field['id'] ?? field['label'] ?? '').toString();
    final label = (field['label'] ?? 'Custom Field').toString();
    final hint = (field['hint'] ?? '').toString();
    final type = (field['type'] ?? 'text').toString();
    final isRequired = field['required'] == true;

    if (id.isEmpty) return const SizedBox.shrink();

    if (type == 'checkbox') {
      final current = _customBoolValues[id] ?? false;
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

    final controller = _customControllers.putIfAbsent(id, () => TextEditingController());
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
            return '$label is required';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Event Registration'),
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: secondaryColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'REGISTRATION FORM',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _eventTitle,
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
              ),
              const SizedBox(height: 22),
              const Text(
                'Attendee Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fullNameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Full Name *',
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
                    return 'Please enter your full name';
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
                  labelText: 'Email Address *',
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
                    return 'Please enter a valid email address';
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
                  labelText: 'Phone Number',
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
                        'Organizer Form Questions',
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
                        'CustomForm',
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
                ..._customFields.map(_buildCustomField),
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
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Confirm & Get Ticket',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.confirmation_number_outlined, color: secondaryColor),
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
