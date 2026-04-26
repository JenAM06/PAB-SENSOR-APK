import 'package:flutter/material.dart';
import 'dart:math';
import 'book_model.dart';
import 'sensor_service.dart';

void main() => runApp(const BookApp());

class BookApp extends StatefulWidget {
  const BookApp({super.key});

  @override
  State<BookApp> createState() => _BookAppState();
}

class _BookAppState extends State<BookApp> {
  ThemeMode _themeMode = ThemeMode.light;
  final BookSensorService _sensorService = BookSensorService();

  @override
  void initState() {
    super.initState();

    // LIGHT SENSOR (GLOBAL)
    _sensorService.startLightSensor((isDark) {
      if (mounted) {
        setState(() {
          _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: BookListScreen(sensorService: _sensorService),
    );
  }
}

class BookListScreen extends StatefulWidget {
  final BookSensorService sensorService;

  const BookListScreen({super.key, required this.sensorService});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final ScrollController _scrollController = ScrollController();
  int? highlightedIndex;

  final List<Book> books = [
    Book(
      title: "Atomic Habits",
      synopsis: "Perubahan kecil, hasil luar biasa. " * 50,
    ),
    Book(
      title: "Deep Work",
      synopsis: "Fokus mendalam di dunia yang terdistraksi. " * 50,
    ),
    Book(
      title: "Clean Architecture",
      synopsis: "Struktur software yang tahan lama. " * 50,
    ),
    Book(
      title: "Flutter Mastery",
      synopsis: "Framework modern untuk aplikasi indah. " * 50,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // ACCELEROMETER → SHUFFLE
    widget.sensorService.startShuffle(() {
      if (mounted) {
        setState(() {
          highlightedIndex = Random().nextInt(books.length);
        });

        _scrollController.animateTo(
          (highlightedIndex! * 90.0),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.sensorService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Manager")),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        itemCount: books.length,
        itemBuilder: (context, i) {
          bool isSelected = highlightedIndex == i;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: Card(
              color: isSelected
                  ? Theme.of(context).primaryColor.withOpacity(0.2)
                  : null,
              elevation: isSelected ? 8 : 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: isSelected
                    ? BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      )
                    : BorderSide.none,
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey,
                  child: Text("${i + 1}"),
                ),
                title: Text(
                  books[i].title,
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(
                        book: books[i],
                        sensorService: widget.sensorService,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final BookSensorService sensorService;

  const BookDetailScreen({
    super.key,
    required this.book,
    required this.sensorService,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    widget.sensorService.startGyroscopeScroll((tilt) {
      if (mounted && _scrollController.hasClients) {
        double newOffset = _scrollController.offset + (tilt * 15);

        if (newOffset < 0) newOffset = 0;
        if (newOffset > _scrollController.position.maxScrollExtent) {
          newOffset = _scrollController.position.maxScrollExtent;
        }

        _scrollController.jumpTo(newOffset);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.sensorService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.title)),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12.0),
                child: Text("💡 Miringkan HP untuk scroll"),
              ),
            ),
            const SizedBox(height: 20),
            Text(widget.book.synopsis, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
