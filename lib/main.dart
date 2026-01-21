import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/kino.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация Hive
  await Hive.initFlutter();
  
  // Регистрация адаптера
  Hive.registerAdapter(KinoAdapter());
  
  // Открытие Box
  await Hive.openBox<Kino>('kinoBox');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кинон',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const KinonScreen(),
    );
  }
}

class KinonScreen extends StatefulWidget {
  const KinonScreen({super.key});

  @override
  State<KinonScreen> createState() => _KinonScreenState();
}

class _KinonScreenState extends State<KinonScreen> {
  late Box<Kino> _kinoBox;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _kinoBox = Hive.box<Kino>('kinoBox');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  void _addKino() {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final yearText = _yearController.text.trim();
    final author = _authorController.text.trim();

    if (name.isEmpty || description.isEmpty || author.isEmpty) {
      return;
    }

    final year = int.tryParse(yearText) ?? DateTime.now().year;

    final kino = Kino()
      ..name = name
      ..description = description
      ..year = year
      ..author = author;

    if (_editingIndex != null) {
      _kinoBox.putAt(_editingIndex!, kino);
      _editingIndex = null;
    } else {
      _kinoBox.add(kino);
    }

    _clearControllers();
    setState(() {});
  }

  void _editKino(int index) {
    final kino = _kinoBox.getAt(index);
    if (kino != null) {
      _nameController.text = kino.name;
      _descriptionController.text = kino.description;
      _yearController.text = kino.year.toString();
      _authorController.text = kino.author;
      _editingIndex = index;
      setState(() {});
    }
  }

  void _removeKino(int index) {
    _kinoBox.deleteAt(index);
    if (_editingIndex == index) {
      _editingIndex = null;
      _clearControllers();
    }
    setState(() {});
  }

  void _clearControllers() {
    _nameController.clear();
    _descriptionController.clear();
    _yearController.clear();
    _authorController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Кинон - Мини Кинопоиск'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Поля для ввода данных о фильме
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Название фильма',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _addKino(),
            ),
            const SizedBox(height: 8),
            
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _authorController,
                    decoration: const InputDecoration(
                      hintText: 'Режиссер',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addKino(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _yearController,
                    decoration: const InputDecoration(
                      hintText: 'Год',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _addKino(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'Описание фильма...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onSubmitted: (_) => _addKino(),
            ),
            
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _addKino,
              child: Text(_editingIndex != null ? 'Обновить фильм' : 'Добавить фильм'),
            ),
            
            const SizedBox(height: 24),

            const Text(
              'Список фильмов:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),

            Expanded(
              child: ValueListenableBuilder<Box<Kino>>(
                valueListenable: _kinoBox.listenable(),
                builder: (context, box, _) {
                  final kinoList = box.values.toList().cast<Kino>();
                  
                  if (kinoList.isEmpty) {
                    return const Center(
                      child: Text('Нет сохраненных фильмов'),
                    );
                  }

                  return ListView.builder(
                    itemCount: kinoList.length,
                    itemBuilder: (context, index) {
                      final kino = kinoList[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(
                            kino.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${kino.author} • ${kino.year}'),
                              const SizedBox(height: 4),
                              Text(
                                kino.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _editKino(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeKino(index),
                              ),
                            ],
                          ),
                          onTap: () => _editKino(index),
                        ),
                      );
                    },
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
