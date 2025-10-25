/*import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/quiz_model.dart';

class QuizScreen extends StatefulWidget {
  final String quizTitle;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    required this.quizTitle,
    required this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int score = 0;
  List<Map<String, dynamic>> answers = [];

  void answerQuestion(int selectedIndex) {
    final currentQuestion = widget.questions[currentIndex];
    bool correct = selectedIndex == currentQuestion.correctIndex;

    if (correct) score++;

    answers.add({
      'question': currentQuestion.question,
      'answer': currentQuestion.options[selectedIndex],
      'correct': correct,
    });

    if (currentIndex < widget.questions.length - 1) {
      setState(() => currentIndex++);
    } else {
      saveQuizAttempt();
      _showQuizResult();
    }
  }

  void saveQuizAttempt() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('quizHistory')
        .add({
          'quizTitle': widget.quizTitle,
          'score': score,
          'totalQuestions': widget.questions.length,
          'answers': answers,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  void _showQuizResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Quiz Completed!"),
        content: Text(
          "You scored $score out of ${widget.questions.length} 🎉",
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, true); // Close quiz screen
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentIndex];
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primaryContainer.withOpacity(0.05),
              colorScheme.background,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress Indicator
            LinearProgressIndicator(
              value: (currentIndex + 1) / widget.questions.length,
              backgroundColor: colorScheme.primary.withOpacity(0.2),
              color: colorScheme.primary,
              minHeight: 6,
            ),
            const SizedBox(height: 20),

            // Question Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              color: colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "Q${currentIndex + 1}: ${question.question}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Options
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, i) {
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: colorScheme.primaryContainer.withOpacity(0.1),
                    child: ListTile(
                      title: Text(
                        question.options[i],
                        style: const TextStyle(fontSize: 16),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => answerQuestion(i),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/quiz_model.dart';

class QuizScreen extends StatefulWidget {
  final String quizTitle;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    required this.quizTitle,
    required this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int score = 0;
  List<Map<String, dynamic>> answers = [];

  void answerQuestion(int selectedIndex) {
    final currentQuestion = widget.questions[currentIndex];
    bool correct = selectedIndex == currentQuestion.correctIndex;
    if (correct) score++;

    answers.add({
      'question': currentQuestion.question,
      'answer': currentQuestion.options[selectedIndex],
      'correct': correct,
    });

    if (currentIndex < widget.questions.length - 1) {
      setState(() => currentIndex++);
    } else {
      saveQuizAttempt();
      _showQuizResult();
    }
  }

  void saveQuizAttempt() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('quizHistory')
        .add({
          'quizTitle': widget.quizTitle,
          'score': score,
          'totalQuestions': widget.questions.length,
          'answers': answers,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  void _showQuizResult() {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Quiz Completed 🎯",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        content: Text(
          "You scored $score out of ${widget.questions.length}",
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: Text("OK", style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final question = widget.questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primaryContainer.withOpacity(0.9),
              colorScheme.primary.withOpacity(0.85),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (currentIndex + 1) / widget.questions.length,
              minHeight: 8,
              backgroundColor: Colors.white24,
              color: Colors.white,
            ),

            const SizedBox(height: 20),

            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white24, width: 1),
              ),
              padding: const EdgeInsets.all(20),
              child: Text(
                "Q${currentIndex + 1}: ${question.question}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, i) {
                  return GestureDetector(
                    onTap: () => answerQuestion(i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 10,
                            offset: const Offset(2, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        question.options[i],
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary.withOpacity(0.9),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
