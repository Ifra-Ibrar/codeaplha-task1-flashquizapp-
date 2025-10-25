/*import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/flashcard.dart';
import '../models/quiz_model.dart';
import 'add_flashcard_screen.dart';
import 'flashcard_view_screen.dart';
import 'about_app_screen.dart';
import 'quiz_screen.dart';
import 'quiz_history_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Flashcard> flashcards = [];
  bool _loading = true;
  int _selectedIndex = 0;

  final List<String> _titles = [
    "Dashboard",
    "Favorites",
    "Categories",
    "About app",
  ];

  // Sample Quiz Questions
  final List<QuizQuestion> sampleQuestions = [
    QuizQuestion(
      question: "What is the capital of France?",
      options: ["London", "Berlin", "Paris", "Rome"],
      correctIndex: 2,
    ),
    QuizQuestion(
      question: "2 + 2 = ?",
      options: ["3", "4", "5", "6"],
      correctIndex: 1,
    ),
    QuizQuestion(
      question: "Flutter is used for?",
      options: ["Web Development", "App Development", "Database", "OS"],
      correctIndex: 1,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  // ===================== Load Flashcards =====================
  Future<void> _loadFlashcards() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('flashcards')
          .get();

      if (!mounted) return;
      setState(() {
        flashcards = snapshot.docs
            .map((doc) => Flashcard.fromDocument(doc))
            .toList();
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading flashcards: $e");
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteFlashcard(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('flashcards')
          .doc(id)
          .delete();
    } catch (e) {
      debugPrint("❌ Error deleting flashcard: $e");
    }
  }

  void _toggleFavorite(int index) async {
    final card = flashcards[index];
    setState(() => card.isFavorite = !card.isFavorite);

    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('flashcards')
            .doc(card.id)
            .update({'isFavorite': card.isFavorite});
      } catch (e) {
        debugPrint("❌ Error updating favorite: $e");
      }
    }
  }

  void _editFlashcard(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFlashcardScreen(
          docId: flashcards[index].id,
          existingFlashcard: flashcards[index],
        ),
      ),
    );
    if (!mounted) return;
    if (result == true) _loadFlashcards();
  }

  void _onAddPressed() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFlashcardScreen()),
    );
    if (!mounted) return;
    if (result == true) _loadFlashcards();
  }

  void _deleteFlashcardDialog(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Flashcard"),
        content: const Text("Are you sure you want to delete this flashcard?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await _deleteFlashcard(flashcards[index].id);
              if (!mounted) return;
              setState(() => flashcards.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCardOptions(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text("Edit Flashcard"),
            onTap: () {
              Navigator.pop(context);
              _editFlashcard(index);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Delete Flashcard"),
            onTap: () {
              Navigator.pop(context);
              _deleteFlashcardDialog(index);
            },
          ),
        ],
      ),
    );
  }

  // ===================== Dashboard =====================
  Widget _buildDashboard(ColorScheme colorScheme) {
    final total = flashcards.length;
    final favs = flashcards.where((f) => f.isFavorite).length;
    final categories = flashcards.map((f) => f.category).toSet().length;

    return RefreshIndicator(
      onRefresh: _loadFlashcards,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Dashboard",
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                Icon(
                  Icons.dashboard_customize,
                  color: colorScheme.primary,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildFancyCard(
                  title: "Total",
                  value: "$total",
                  icon: Icons.style,
                  color: Colors.indigoAccent,
                  gradient: [Colors.indigoAccent, Colors.blueAccent],
                ),
                _buildFancyCard(
                  title: "Favorites",
                  value: "$favs",
                  icon: Icons.favorite,
                  color: Colors.pinkAccent,
                  gradient: [Colors.pinkAccent, Colors.redAccent],
                ),
                _buildFancyCard(
                  title: "Categories",
                  value: "$categories",
                  icon: Icons.category,
                  color: Colors.orangeAccent,
                  gradient: [Colors.orangeAccent, Colors.deepOrange],
                ),
              ],
            ),
            const SizedBox(height: 25),
            Text(
              "Your Flashcards",
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (flashcards.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Text("No flashcards yet. Tap + to add one!"),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: flashcards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 150,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final card = flashcards[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FlashcardViewScreen(
                            flashcards: flashcards,
                            startIndex: index,
                          ),
                        ),
                      );
                    },
                    onLongPress: () => _showCardOptions(index),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primaryContainer.withOpacity(0.85),
                            colorScheme.primary.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(2, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    card.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => _toggleFavorite(index),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') _editFlashcard(index);
                                    if (value == 'delete') {
                                      _deleteFlashcardDialog(index);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text("Edit"),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        "Delete",
                                        style: TextStyle(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              card.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.category,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFancyCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required List<Color> gradient,
  }) {
    return Expanded(
      child: Container(
        height: 110,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(2, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== Favorites =====================
  Widget _buildFavorites(ColorScheme colorScheme) {
    final favs = flashcards.where((f) => f.isFavorite).toList();
    if (favs.isEmpty) return const Center(child: Text("No favorites yet 💔"));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favs.length,
      itemBuilder: (context, index) {
        final f = favs[index];
        return Card(
          child: ListTile(
            title: Text(f.question),
            subtitle: Text(f.answer),
            trailing: const Icon(Icons.favorite, color: Colors.pink),
          ),
        );
      },
    );
  }

  // ===================== Categories =====================
  Widget _buildCategories(ColorScheme colorScheme) {
    final grouped = <String, List<Flashcard>>{};
    for (var f in flashcards) {
      grouped.putIfAbsent(f.category, () => []).add(f);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: grouped.entries.map((e) {
        return Card(
          child: ListTile(
            title: Text(e.key),
            subtitle: Text("${e.value.length} flashcards"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FlashcardViewScreen(flashcards: e.value, startIndex: 0),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  // ===================== Quiz Functions =====================
  void _startQuiz() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuizScreen(quizTitle: "Sample Quiz", questions: sampleQuestions),
      ),
    );

    if (!mounted) return;
    if (result == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Quiz completed!")));
    }
  }

  // ===================== Scaffold & Drawer =====================
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pages = [
      _buildDashboard(colorScheme),
      _buildFavorites(colorScheme),
      _buildCategories(colorScheme),
      const AboutAppScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
      ),
      drawer: _buildDrawer(context),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _onAddPressed,
              backgroundColor: colorScheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : pages[_selectedIndex],
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(_auth.currentUser?.displayName ?? "User"),
            accountEmail: Text(_auth.currentUser?.email ?? ""),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.blueAccent, size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => _changeTab(0),
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text("Favorites"),
            onTap: () => _changeTab(1),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text("Categories"),
            onTap: () => _changeTab(2),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text("About App"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutAppScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.quiz),
            title: const Text("Take Quiz"),
            onTap: () {
              Navigator.pop(context);
              _startQuiz();
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Quiz History"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizHistoryScreen()),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text("Dark Mode"),
            secondary: const Icon(Icons.dark_mode),
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () async {
              await _auth.signOut();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _changeTab(int index) {
    if (!mounted) return;
    setState(() => _selectedIndex = index);
    Navigator.pop(context); // close drawer
  }
}
*/
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/flashcard.dart';
import '../models/quiz_model.dart';
import 'add_flashcard_screen.dart';
import 'flashcard_view_screen.dart';
import 'about_app_screen.dart';
import 'quiz_screen.dart';
import 'quiz_history_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Flashcard> flashcards = [];
  bool _loading = true;
  int _selectedIndex = 0;
  bool _localDarkMode = false;

  final List<String> _titles = [
    "Dashboard",
    "Favorites",
    "Categories",
    "About App",
  ];

  final List<QuizQuestion> sampleQuestions = [
    QuizQuestion(
      question: "What is the capital of France?",
      options: ["London", "Berlin", "Paris", "Rome"],
      correctIndex: 2,
    ),
    QuizQuestion(
      question: "2 + 2 = ?",
      options: ["3", "4", "5", "6"],
      correctIndex: 1,
    ),
    QuizQuestion(
      question: "Flutter is used for?",
      options: ["Web Development", "App Development", "Database", "OS"],
      correctIndex: 1,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _localDarkMode = widget.isDarkMode;
    _loadFlashcards();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDarkMode != widget.isDarkMode) {
      setState(() => _localDarkMode = widget.isDarkMode);
    }
  }

  Future<void> _loadFlashcards() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('flashcards')
          .get();

      if (!mounted) return;
      setState(() {
        flashcards = snapshot.docs
            .map((doc) => Flashcard.fromDocument(doc))
            .toList();
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading flashcards: $e");
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteFlashcard(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('flashcards')
          .doc(id)
          .delete();
    } catch (e) {
      debugPrint("❌ Error deleting flashcard: $e");
    }
  }

  void _toggleFavorite(int index) async {
    final card = flashcards[index];
    setState(() => card.isFavorite = !card.isFavorite);

    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('flashcards')
            .doc(card.id)
            .update({'isFavorite': card.isFavorite});
      } catch (e) {
        debugPrint("❌ Error updating favorite: $e");
      }
    }
  }

  void _editFlashcard(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFlashcardScreen(
          docId: flashcards[index].id,
          existingFlashcard: flashcards[index],
        ),
      ),
    );
    if (!mounted) return;
    if (result == true) _loadFlashcards();
  }

  void _onAddPressed() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFlashcardScreen()),
    );
    if (!mounted) return;
    if (result == true) _loadFlashcards();
  }

  void _deleteFlashcardDialog(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Flashcard"),
        content: const Text("Are you sure you want to delete this flashcard?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await _deleteFlashcard(flashcards[index].id);
              if (!mounted) return;
              setState(() => flashcards.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCardOptions(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text("Edit Flashcard"),
            onTap: () {
              Navigator.pop(context);
              _editFlashcard(index);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Delete Flashcard"),
            onTap: () {
              Navigator.pop(context);
              _deleteFlashcardDialog(index);
            },
          ),
        ],
      ),
    );
  }

  // Dashboard
  Widget _buildDashboard(ColorScheme colorScheme) {
    final total = flashcards.length;
    final favs = flashcards.where((f) => f.isFavorite).length;
    final categories = flashcards.map((f) => f.category).toSet().length;

    return RefreshIndicator(
      onRefresh: _loadFlashcards,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Dashboard",
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                Icon(
                  Icons.dashboard_customize,
                  color: colorScheme.primary,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildFancyCard(
                  title: "Total",
                  value: "$total",
                  icon: Icons.style,
                  gradient: [Colors.indigoAccent, Colors.blueAccent],
                ),
                _buildFancyCard(
                  title: "Favorites",
                  value: "$favs",
                  icon: Icons.favorite,
                  gradient: [Colors.pinkAccent, Colors.redAccent],
                ),
                _buildFancyCard(
                  title: "Categories",
                  value: "$categories",
                  icon: Icons.category,
                  gradient: [Colors.orangeAccent, Colors.deepOrange],
                ),
              ],
            ),
            const SizedBox(height: 25),
            Text(
              "Your Flashcards",
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (flashcards.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Text("No flashcards yet. Tap + to add one!"),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: flashcards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 150,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final card = flashcards[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FlashcardViewScreen(
                            flashcards: flashcards,
                            startIndex: index,
                          ),
                        ),
                      );
                    },
                    onLongPress: () => _showCardOptions(index),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primaryContainer.withOpacity(0.85),
                            colorScheme.primary.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(2, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    card.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => _toggleFavorite(index),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') _editFlashcard(index);
                                    if (value == 'delete')
                                      _deleteFlashcardDialog(index);
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text("Edit"),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        "Delete",
                                        style: TextStyle(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              card.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.category,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFancyCard({
    required String title,
    required String value,
    required IconData icon,
    required List<Color> gradient,
  }) {
    return Expanded(
      child: Container(
        height: 110,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(2, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavorites(ColorScheme colorScheme) {
    final favs = flashcards.where((f) => f.isFavorite).toList();
    if (favs.isEmpty) return const Center(child: Text("No favorites yet 💔"));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favs.length,
      itemBuilder: (context, index) {
        final f = favs[index];
        return Card(
          child: ListTile(
            title: Text(f.question),
            subtitle: Text(f.answer),
            trailing: const Icon(Icons.favorite, color: Colors.pink),
          ),
        );
      },
    );
  }

  Widget _buildCategories(ColorScheme colorScheme) {
    final grouped = <String, List<Flashcard>>{};
    for (var f in flashcards) grouped.putIfAbsent(f.category, () => []).add(f);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: grouped.entries.map((e) {
        return Card(
          child: ListTile(
            title: Text(e.key),
            subtitle: Text("${e.value.length} flashcards"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FlashcardViewScreen(flashcards: e.value, startIndex: 0),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  void _startQuiz() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuizScreen(quizTitle: "Sample Quiz", questions: sampleQuestions),
      ),
    );
    if (!mounted) return;
    if (result == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Quiz completed!")));
    }
  }

  void _changeTab(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final pages = [
      _buildDashboard(colorScheme),
      _buildFavorites(colorScheme),
      _buildCategories(colorScheme),
      const AboutAppScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
      ),
      drawer: _buildDrawer(context),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _onAddPressed,
              backgroundColor: colorScheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : pages[_selectedIndex],
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(_auth.currentUser?.displayName ?? "User"),
            accountEmail: Text(_auth.currentUser?.email ?? ""),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.blueAccent, size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => _changeTab(0),
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text("Favorites"),
            onTap: () => _changeTab(1),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text("Categories"),
            onTap: () => _changeTab(2),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text("About App"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutAppScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.quiz),
            title: const Text("Take Quiz"),
            onTap: () {
              Navigator.pop(context);
              _startQuiz();
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Quiz History"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizHistoryScreen()),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text("Dark Mode"),
            secondary: const Icon(Icons.dark_mode),
            value: _localDarkMode,
            onChanged: (val) {
              setState(() => _localDarkMode = val);
              widget.onThemeChanged(
                val,
              ); // ✅ triggers theme change in MaterialApp
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () async {
              await _auth.signOut();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
