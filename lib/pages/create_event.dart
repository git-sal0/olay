
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'custom_form.dart';

class CreateEventPage extends StatefulWidget {
  final Map<String, dynamic>? eventToEdit;

  const CreateEventPage({
    super.key,
    this.eventToEdit,
  });

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  static const Color pink = Color(0xFFC90050);
  static const Color yellow = Color(0xFFFFD447);
  static const Color dark = Color(0xFF19151A);
  static const Color background = Color(0xFFFFF5F8);

  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  final priceController = TextEditingController();
  final placesController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  File? selectedImage;
  String? selectedCategory;
  String selectedPayment = 'Gratuit';

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final List<Map<String, dynamic>> questions = [];

  final List<String> categories = const [
    'Musique',
    'Sport',
    'Culture',
    'Formation',
    'Conférence',
    'Autre',
  ];

  bool get isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();

    final event = widget.eventToEdit;

    if (event != null) {
      titleController.text = event['title']?.toString() ?? '';
      descriptionController.text =
          event['description']?.toString() ?? '';
      locationController.text = event['city']?.toString() ?? '';
      placesController.text = event['places']?.toString() ?? '';

      selectedCategory = event['category']?.toString();
      selectedPayment = event['payment']?.toString() ?? 'Gratuit';

      if (selectedPayment == 'Payant') {
        final rawPrice = event['price']?.toString() ?? '';
        priceController.text = rawPrice.replaceAll(' DH', '');
      }

      if (event['imagePath'] != null &&
          event['imagePath'].toString().isNotEmpty) {
        final file = File(event['imagePath'].toString());
        if (file.existsSync()) {
          selectedImage = file;
        }
      }

      if (event['questions'] is List) {
        questions.addAll(
          (event['questions'] as List).map(
            (q) => Map<String, dynamic>.from(q as Map),
          ),
        );
      }

      final dateText = event['date']?.toString() ?? '';
      final datePart = dateText.split(' à ').first;
      selectedDate = _parseDate(datePart);

      final parts = dateText.split(' à ');
      if (parts.length > 1) {
        selectedTime = _parseTime(parts[1]);
      }
    }
  }

  DateTime? _parseDate(String value) {
    final p = value.split('/');

    if (p.length != 3) return null;

    final d = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    final y = int.tryParse(p[2]);

    if (d == null || m == null || y == null) return null;

    return DateTime(y, m, d);
  }

  TimeOfDay? _parseTime(String value) {
    final p = value.split(':');

    if (p.length != 2) return null;

    final h = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);

    if (h == null || m == null) return null;

    return TimeOfDay(hour: h, minute: m);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    priceController.dispose();
    placesController.dispose();
    super.dispose();
  }

  Future<void> chooseImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null && mounted) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: pink),
        ),
        child: child!,
      ),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: pink),
        ),
        child: child!,
      ),
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  Future<void> openCustomForm() async {
    final result = await Navigator.push<List<Map<String, dynamic>>>(
      context,
      MaterialPageRoute(
        builder: (_) => CustomForm(
          initialQuestions: questions,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        questions
          ..clear()
          ..addAll(result);
      });
    }
  }

  String get dateText {
    if (selectedDate == null) return 'Choisir une date';

    return '${selectedDate!.day.toString().padLeft(2, '0')}/'
        '${selectedDate!.month.toString().padLeft(2, '0')}/'
        '${selectedDate!.year}';
  }

  String get timeText {
    if (selectedTime == null) return 'Choisir une heure';

    return '${selectedTime!.hour.toString().padLeft(2, '0')}:'
        '${selectedTime!.minute.toString().padLeft(2, '0')}';
  }

  void publishEvent() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCategory == null ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez compléter la catégorie, la date et l’heure.',
          ),
        ),
      );
      return;
    }

    if (selectedPayment == 'Payant' &&
        priceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le prix.'),
        ),
      );
      return;
    }

    final event = <String, dynamic>{
      'title': titleController.text.trim(),
      'city': locationController.text.trim(),
      'date': '$dateText à $timeText',
      'price': selectedPayment == 'Gratuit'
          ? 'Gratuit'
          : '${priceController.text.trim()} DH',
      'payment': selectedPayment,
      'places': placesController.text.trim(),
      'category': selectedCategory!,
      'description': descriptionController.text.trim(),
      'imagePath': selectedImage?.path ?? '',
      'questions': questions
          .map((q) => Map<String, dynamic>.from(q))
          .toList(),
    };

    Navigator.pop(context, event);
  }

  InputDecoration decoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: pink.withOpacity(.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: pink, width: 1.5),
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 22),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: pink.withOpacity(.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: pink, size: 20),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: dark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget dateButton(
    String text,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          text,
          overflow: TextOverflow.ellipsis,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: pink,
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 8,
          ),
          side: BorderSide(color: pink.withOpacity(.25)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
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
        title: Text(
          isEditing ? 'Modifier un événement' : 'Créer un événement',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: dark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OLAY EVENTS ✨',
                      style: TextStyle(
                        color: yellow,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Donnez vie à votre événement !',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Complétez les informations et préparez votre formulaire d’inscription.',
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              sectionTitle(
                'Image de l’événement',
                Icons.image_outlined,
              ),

              GestureDetector(
                onTap: chooseImage,
                child: Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: pink.withOpacity(.2),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: selectedImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              selectedImage!,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: IconButton.filled(
                                onPressed: () {
                                  setState(() => selectedImage = null);
                                },
                                icon: const Icon(Icons.close),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: pink,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: pink,
                              size: 42,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Ajouter une image',
                              style: TextStyle(
                                color: pink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              sectionTitle(
                'Informations générales',
                Icons.info_outline,
              ),

              TextFormField(
                controller: titleController,
                decoration: decoration(
                  'Titre de l’événement',
                  'Ex : Festival de musique',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Saisissez le titre'
                        : null,
              ),

              const SizedBox(height: 13),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: decoration(
                  'Catégorie',
                  'Choisir une catégorie',
                ),
                items: categories.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  );
                }).toList(),
                onChanged: (v) {
                  setState(() => selectedCategory = v);
                },
              ),

              const SizedBox(height: 13),

              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: decoration(
                  'Description',
                  'Présentez votre événement',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Saisissez une description'
                        : null,
              ),

              sectionTitle(
                'Date et lieu',
                Icons.location_on_outlined,
              ),

              Row(
                children: [
                  dateButton(
                    dateText,
                    Icons.calendar_month,
                    chooseDate,
                  ),
                  const SizedBox(width: 10),
                  dateButton(
                    timeText,
                    Icons.access_time,
                    chooseTime,
                  ),
                ],
              ),

              const SizedBox(height: 13),

              TextFormField(
                controller: locationController,
                decoration: decoration(
                  'Ville / Lieu',
                  'Ex : Agadir',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Saisissez le lieu'
                        : null,
              ),

              sectionTitle(
                'Tarification et places',
                Icons.confirmation_number_outlined,
              ),

              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Gratuit'),
                      selected: selectedPayment == 'Gratuit',
                      selectedColor: const Color(0xFFFFDCE8),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selectedPayment == 'Gratuit'
                            ? pink
                            : dark,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => selectedPayment = 'Gratuit');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Payant'),
                      selected: selectedPayment == 'Payant',
                      selectedColor: const Color(0xFFFFDCE8),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selectedPayment == 'Payant'
                            ? pink
                            : dark,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => selectedPayment = 'Payant');
                      },
                    ),
                  ),
                ],
              ),

              if (selectedPayment == 'Payant') ...[
                const SizedBox(height: 13),
                TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: decoration(
                    'Prix (DH)',
                    'Ex : 100',
                  ),
                ),
              ],

              const SizedBox(height: 13),

              TextFormField(
                controller: placesController,
                keyboardType: TextInputType.number,
                decoration: decoration(
                  'Nombre de places',
                  'Ex : 50',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Saisissez le nombre de places'
                        : null,
              ),

              sectionTitle(
                'Inscription des participants',
                Icons.assignment_outlined,
              ),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: pink.withOpacity(.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personnalisez les questions que les participants devront remplir lors de leur réservation.',
                      style: TextStyle(
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: openCustomForm,
                        icon: const Icon(
                          Icons.assignment_outlined,
                        ),
                        label: const Text(
                          'Formulaire personnalisé',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pink,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: pink),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 9),

                    Text(
                      '${questions.length} question(s) enregistrée(s)',
                      style: const TextStyle(
                        color: pink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: publishEvent,
                  icon: Icon(
                    isEditing
                        ? Icons.save_outlined
                        : Icons.send,
                  ),
                  label: Text(
                    isEditing
                        ? 'Enregistrer les modifications'
                        : 'Publier l’événement',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
