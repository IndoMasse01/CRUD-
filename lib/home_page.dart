import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'note.dart';
import 'note_form_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const HomePage({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  // Data Kategori
  final List<String> _categories = [
    'Semua',
    'Kuliah',
    'Organisasi',
    'Pribadi',
    'Lain-Lain'
  ];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // --- CRUD Logic: READ (Load dari SharedPrefs) ---
  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    if (notesJson != null) {
      final List<dynamic> decodedList = jsonDecode(notesJson);
      setState(() {
        _notes = decodedList.map((item) => Note.fromMap(item)).toList();
        _applyFilter();
      });
    }
  }

  // --- CRUD Logic: SAVE (Simpan ke SharedPrefs) ---
  Future<void> _saveNotesToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList =
        jsonEncode(_notes.map((note) => note.toMap()).toList());
    await prefs.setString('notes', encodedList);
  }

  // --- Logika Filter & Search ---
  void _applyFilter() {
    setState(() {
      _filteredNotes = _notes.where((note) {
        final matchCategory =
            _selectedCategory == 'Semua' || note.category == _selectedCategory;
        final matchSearch = note.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            note.content.toLowerCase().contains(_searchQuery.toLowerCase());
        return matchCategory && matchSearch;
      }).toList();

      // Sort: Terbaru di atas
      _filteredNotes.sort((a, b) => b.date.compareTo(a.date));
    });
  }

  // --- CRUD Logic: DELETE ---
  void _deleteNote(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text('Catatan yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _notes.removeWhere((note) => note.id == id);
                _applyFilter();
                _saveNotesToPrefs();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Catatan berhasil dihapus')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // --- Navigasi ke Form (Create / Update) ---
  Future<void> _openForm({Note? existingNote}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormPage(existingNote: existingNote),
      ),
    );

    if (result != null) {
      setState(() {
        if (existingNote != null) {
          // Update
          final index = _notes.indexWhere((n) => n.id == existingNote.id);
          if (index != -1) _notes[index] = result;
        } else {
          // Create
          _notes.add(result);
        }
        _applyFilter();
        _saveNotesToPrefs();
      });
    }
  }

  // Helper Warna Kategori
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Kuliah': return Colors.blue;
      case 'Organisasi': return Colors.pink;
      case 'Pribadi': return Colors.green;
      case 'Lain-lain': return Colors.amber;
      default: return Colors.grey;
    }
  }

  // Helper Ikon Kategori
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Kuliah': return Icons.school;
      case 'Organisasi': return Icons.assignment;
      case 'Pribadi': return Icons.home;
      case 'Lain-lain': return Icons.lightbulb;
      default: return Icons.note;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Student Notes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [Colors.blueGrey.shade900, Colors.blueGrey.shade800]
                        : [Colors.indigo.shade400, Colors.purple.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(widget.isDarkMode
                    ? Icons.wb_sunny
                    : Icons.nightlight_round),
                onPressed: widget.toggleTheme,
              ),
            ],
          ),
        ],
        body: Column(
          children: [
            // --- SEARCH BAR & FILTER ---
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari catatan...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    onChanged: (val) {
                      _searchQuery = val;
                      _applyFilter();
                    },
                  ),
                  const SizedBox(height: 12),
                  // Filter Kategori (Chips)
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(cat),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = cat;
                                _applyFilter();
                              });
                            },
                            backgroundColor:
                                isDark ? Colors.grey[800] : Colors.white,
                            selectedColor: Colors.indigo.withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.indigo
                                  : (isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600]),
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.indigo
                                    : (isDark
                                        ? Colors.grey[700]!
                                        : Colors.grey[300]!),
                              ),
                            ),
                            showCheckmark: false,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // --- LIST DATA ---
            Expanded(
              child: _filteredNotes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.book, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada catatan',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredNotes.length,
                      itemBuilder: (context, index) {
                        final note = _filteredNotes[index];
                        final color = _getCategoryColor(note.category);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _openForm(existingNote: note),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header Kartu
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(_getCategoryIcon(note.category),
                                                size: 14, color: color),
                                            const SizedBox(width: 6),
                                            Text(
                                              note.category.toUpperCase(),
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _deleteNote(note.id),
                                        child: Icon(Icons.delete_outline,
                                            size: 20, color: Colors.red[300]),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Judul & Konten
                                  Text(
                                    note.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    note.content,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Footer Tanggal
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today,
                                          size: 12, color: Colors.grey[500]),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${note.date.year}-${note.date.month.toString().padLeft(2, '0')}-${note.date.day.toString().padLeft(2, '0')}",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add),
      ),
    );
  }
}