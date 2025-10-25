/*class Flashcard {
  String question;
  String answer;
  String category; // 🟢 New field
  bool isFavorite;

  Flashcard({
    required this.question,
    required this.answer,
    required this.category,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'question': question,
    'answer': answer,
    'category': category,
    'isFavorite': isFavorite,
  };

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      question: json['question'],
      answer: json['answer'],
      category: json['category'] ?? "General",
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}
*/
/*import 'package:cloud_firestore/cloud_firestore.dart';

class Flashcard {
  final String id;
  final String question;
  final String answer;
  final String category;
  bool isFavorite; // ❤️ Added favorite support

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
    this.isFavorite = false, // default false
  });

  /// 🔵 Convert Firestore document to Flashcard object
  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] ?? '',
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
      category: json['category'] ?? 'General',
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  /// 🟢 Convert Flashcard object to Map (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'category': category,
      'isFavorite': isFavorite,
    };
  }

  /// 🟣 Helper for Firestore snapshot
  factory Flashcard.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Flashcard(
      id: doc.id,
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
      category: data['category'] ?? 'General',
      isFavorite: data['isFavorite'] ?? false,
    );
  }

  /// 🧩 Copy method (useful for edits)
  Flashcard copyWith({
    String? id,
    String? question,
    String? answer,
    String? category,
    bool? isFavorite,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}*/
import 'package:cloud_firestore/cloud_firestore.dart';

class Flashcard {
  final String id;
  final String question;
  final String answer;
  final String category;
  bool isFavorite;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
    this.isFavorite = false,
  });

  // Convert Flashcard to Map (for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'category': category,
      'isFavorite': isFavorite,
    };
  }

  // Create Flashcard from Firestore document
  factory Flashcard.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Flashcard(
      id: doc.id,
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
      category: data['category'] ?? 'General',
      isFavorite: data['isFavorite'] ?? false,
    );
  }
}
