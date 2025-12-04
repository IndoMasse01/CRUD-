import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import ini harus sesuai dengan "name:" yang ada di pubspec.yaml
// Jika di pubspec.yaml namanya 'student_notes_app', maka baris ini benar.
import 'package:student_notes_app/main.dart';

void main() {
  testWidgets('Cek apakah aplikasi bisa dibuka', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Cek apakah ada widget MaterialApp (tanda aplikasi berjalan)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}