
import 'package:flutter/material.dart';

const Color pink = Color(0xFFC90050);
const Color yellow = Color(0xFFFFD447);
const Color dark = Color(0xFF19151A);
const Color background = Color(0xFFFFF5F8);

class CustomForm extends StatefulWidget {
  final List<Map<String, dynamic>> initialQuestions;

  const CustomForm({
    super.key,
    this.initialQuestions = const [],
  });

  @override
  State<CustomForm> createState() => _CustomFormState();
}

class _CustomFormState extends State<CustomForm> {
  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();

    questions = widget.initialQuestions
        .map((q) => Map<String, dynamic>.from(q))
        .toList();
  }

  Future<void> addQuestion() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => const AddQuestionDialog(),
    );

    if (!mounted || result == null) return;

    setState(() {
      questions.add(result);
    });
  }

  void deleteQuestion(int index) {
    setState(() {
      questions.removeAt(index);
    });
  }

  void saveForm() {
    Navigator.pop(context, questions);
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
        title: const Text(
          'Formulaire personnalisé',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Carte principale
                    Container(
                      width: double.infinity,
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
                          SizedBox(height: 12),
                          Text(
                            'Créez votre formulaire',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'Ajoutez les questions que les participants '
                            'devront remplir lors de leur inscription.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Titre des questions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mes questions',
                          style: TextStyle(
                            color: dark,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${questions.length} question(s)',
                          style: const TextStyle(
                            color: pink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Aucun résultat
                    if (questions.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: pink.withOpacity(.15),
                          ),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.quiz_outlined,
                              size: 48,
                              color: pink,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Aucune question pour le moment',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: dark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Cliquez sur le bouton ci-dessous '
                              'pour ajouter une question.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Liste des questions
                    ...List.generate(questions.length, (index) {
                      final question = questions[index];
                      final options =
                          List<String>.from(question['options'] ?? []);

                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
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
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    question['title'] ?? '',
                                    style: const TextStyle(
                                      color: dark,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => deleteQuestion(index),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: pink,
                                  ),
                                ),
                              ],
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: pink.withOpacity(.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                question['type'] ?? '',
                                style: const TextStyle(
                                  color: pink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                            if (options.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ...options.map(
                                (option) => Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        size: 7,
                                        color: pink,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(option)),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Icon(
                                  question['required'] == true
                                      ? Icons.check_circle_outline
                                      : Icons.info_outline,
                                  size: 15,
                                  color: question['required'] == true
                                      ? pink
                                      : Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  question['required'] == true
                                      ? 'Obligatoire'
                                      : 'Facultative',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 10),

                    // Ajouter une question
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: addQuestion,
                        icon: const Icon(Icons.add, color: pink),
                        label: const Text(
                          'Ajouter une question',
                          style: TextStyle(
                            color: pink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: pink),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),

            // Bouton enregistrer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: dark.withOpacity(.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 53,
                child: ElevatedButton(
                  onPressed: saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Enregistrer le formulaire',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dialog pour ajouter une question

class AddQuestionDialog extends StatefulWidget {
  const AddQuestionDialog({super.key});

  @override
  State<AddQuestionDialog> createState() => _AddQuestionDialogState();
}

class _AddQuestionDialogState extends State<AddQuestionDialog> {
  final titleController = TextEditingController();
  final optionsController = TextEditingController();

  final List<String> questionTypes = [
    'Réponse courte',
    'Réponse longue',
    'Choix multiple',
    'Liste déroulante',
  ];

  String selectedType = 'Réponse courte';
  bool isRequired = true;

  @override
  void dispose() {
    titleController.dispose();
    optionsController.dispose();
    super.dispose();
  }

  void addQuestion() {
    final title = titleController.text.trim();

    final options = optionsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le titre de la question.'),
        ),
      );
      return;
    }

    final needsOptions = selectedType == 'Choix multiple' ||
        selectedType == 'Liste déroulante';

    if (needsOptions && options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez au moins deux options.'),
        ),
      );
      return;
    }

    Navigator.pop(context, {
      'title': title,
      'type': selectedType,
      'required': isRequired,
      'options': needsOptions ? options : <String>[],
    });
  }

  InputDecoration dialogDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: pink.withOpacity(.2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: pink,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final needsOptions = selectedType == 'Choix multiple' ||
        selectedType == 'Liste déroulante';

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'Ajouter une question',
        style: TextStyle(
          color: dark,
          fontWeight: FontWeight.w800,
          fontSize: 19,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: dialogDecoration(
                'Titre de la question',
                'Ex: Quel est votre nom ?',
              ),
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              initialValue: selectedType,
              isExpanded: true,
              decoration: dialogDecoration(
                'Type de question',
                'Choisir un type',
              ),
              items: questionTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedType = value;
                });
              },
            ),

            if (needsOptions) ...[
              const SizedBox(height: 18),
              TextField(
                controller: optionsController,
                maxLines: 4,
                decoration: dialogDecoration(
                  'Options de réponse',
                  'Option 1\nOption 2\nOption 3',
                ).copyWith(
                  helperText: 'Écrivez chaque option sur une ligne.',
                ),
              ),
            ],

            const SizedBox(height: 12),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: pink,
              title: const Text(
                'Question obligatoire',
                style: TextStyle(
                  fontSize: 14,
                  color: dark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: isRequired,
              onChanged: (value) {
                setState(() {
                  isRequired = value ?? true;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Annuler',
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: addQuestion,
          style: ElevatedButton.styleFrom(
            backgroundColor: pink,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          child: const Text(
            'Ajouter',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
