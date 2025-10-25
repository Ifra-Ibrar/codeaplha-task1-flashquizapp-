import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/flashcard.dart';

class AddFlashcardScreen extends StatefulWidget {
  final String? docId; // For editing existing flashcard
  final Flashcard? existingFlashcard;

  const AddFlashcardScreen({super.key, this.docId, this.existingFlashcard});

  @override
  State<AddFlashcardScreen> createState() => _AddFlashcardScreenState();
}

class _AddFlashcardScreenState extends State<AddFlashcardScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();

  String? _selectedCategory;
  bool _isFavorite = false;
  bool _isLoading = false;

  final List<String> _categories = [
    'General',
    'Science',
    'Math',
    'History',
    'Language',
    'Programming',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingFlashcard != null) {
      final card = widget.existingFlashcard!;
      _questionController.text = card.question;
      _answerController.text = card.answer;
      _selectedCategory = card.category;
      _isFavorite = card.isFavorite;
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _saveFlashcard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('flashcards');

      final flashcard = Flashcard(
        id: widget.docId ?? '',
        question: _questionController.text.trim(),
        answer: _answerController.text.trim(),
        category: _selectedCategory ?? "General",
        isFavorite: _isFavorite,
      );

      if (widget.docId != null) {
        await userRef.doc(widget.docId).update(flashcard.toMap());
      } else {
        await userRef.add(flashcard.toMap());
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(widget.docId != null ? "Edit Flashcard" : "Add Flashcard"),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.redAccent : Colors.white,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Section: Question
                    _buildCardContainer(
                      child: _buildTextField(
                        controller: _questionController,
                        label: "Question",
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Section: Answer
                    _buildCardContainer(
                      child: _buildTextField(
                        controller: _answerController,
                        label: "Answer",
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Section: Category
                    _buildCardContainer(
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Category",
                          border: InputBorder.none,
                        ),
                        value: _selectedCategory,
                        items: _categories
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedCategory = value),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveFlashcard,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                        ),
                        icon: const Icon(Icons.save),
                        label: Text(
                          widget.docId != null
                              ? "Update Flashcard"
                              : "Save Flashcard",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required ColorScheme colorScheme,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, border: InputBorder.none),
      validator: (value) => value!.isEmpty ? "Enter $label" : null,
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2A2A3D), const Color(0xFF3A3A5A)]
              : [Colors.white, Colors.deepPurple.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.deepPurple.withOpacity(0.25)
                : Colors.deepPurple.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
