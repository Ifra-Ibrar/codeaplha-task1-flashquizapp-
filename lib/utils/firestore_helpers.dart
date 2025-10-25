import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> saveQuizAttempt({
  required String quizTitle,
  required int score,
  required int totalQuestions,
  required List<Map<String, dynamic>> answers,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final historyRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('quizHistory');

  await historyRef.add({
    'quizTitle': quizTitle,
    'score': score,
    'totalQuestions': totalQuestions,
    'answers': answers,
    'timestamp': FieldValue.serverTimestamp(),
  });
}
