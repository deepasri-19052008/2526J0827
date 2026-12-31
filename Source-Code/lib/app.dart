import 'package:material_ui/material_ui.dart';

class WordivaApp extends StatelessWidget {
  const WordivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wordiva',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const WordivaHomeScreen(),
    );
  }
}

class WordivaHomeScreen extends StatelessWidget {
  const WordivaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wordiva')),
      body: const Center(
        child: Text('Welcome to Wordiva'),
      ),
    );
  }
}
