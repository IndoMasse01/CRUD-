import 'package:flutter/material.dart';
import 'note.dart';

class NoteFormPage extends StatefulWidget {
  final Note? existingNote;

  const NoteFormPage({super.key, this.existingNote});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  
  // Default Kategori
  String _selectedCategory = 'Kuliah';
  final List<String> _categories = ['Kuliah', 'Organisasi', 'Pribadi', 'Lain-lain'];

  bool get isEditMode => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingNote?.title ?? '');
    _contentController =
        TextEditingController(text: widget.existingNote?.content ?? '');
    
    if (isEditMode) {
      _selectedCategory = widget.existingNote!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (!_formKey.currentState!.validate()) return;

    final note = Note(
      // Jika edit mode, pakai ID lama. Jika baru, generate ID dari waktu sekarang.
      id: isEditMode ? widget.existingNote!.id : DateTime.now().toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      category: _selectedCategory,
      // Tanggal selalu diupdate saat disimpan
      date: DateTime.now(),
    );

    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Catatan' : 'Buat Catatan Baru'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: _saveNote,
              icon: const Icon(Icons.check),
              label: const Text('Simpan'),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? Colors.indigoAccent : Colors.indigo,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Input Judul
              TextFormField(
                controller: _titleController,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'Judul Catatan',
                  border: InputBorder.none,
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const Divider(),
              
              // 2. Dropdown Kategori
              const SizedBox(height: 10),
              const Text('Kategori', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Row(
                      children: [
                        Icon(
                          cat == 'Kuliah' ? Icons.school :
                          cat == 'Organisasi' ? Icons.assignment :
                          cat == 'Pribadi' ? Icons.home : Icons.lightbulb,
                          size: 18,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Text(cat),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),

              const SizedBox(height: 24),

              // 3. Input Konten
              Container(
                constraints: const BoxConstraints(minHeight: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                  ),
                ),
                child: TextFormField(
                  controller: _contentController,
                  maxLines: null,
                  decoration: const InputDecoration.collapsed(
                    hintText: 'Tulis detail catatanmu di sini...',
                  ),
                  validator: (val) => val == null || val.isEmpty 
                      ? 'Isi catatan tidak boleh kosong' : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}