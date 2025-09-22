import 'package:flutter/material.dart';
import 'package:finalproject/db/books_database.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';

import '../main.dart';
import 'login_page.dart';

class BookPage extends StatefulWidget {
  const BookPage({super.key});

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final booksDB = BooksDatabase();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _genreController = TextEditingController();
  final _searchController = TextEditingController();

  String _imageURL = '';
  List<dynamic> allBooks = [];
  List<dynamic> filteredBooks = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredBooks = allBooks.where((book) {
        final title = book['Title']?.toLowerCase() ?? '';
        final author = book['Author']?.toLowerCase() ?? '';
        final genre = book['Genre']?.toLowerCase() ?? '';
        return title.contains(query) ||
            author.contains(query) ||
            genre.contains(query);
      }).toList();
    });
  }

  Future<void> pickImage() async {
    print("📦 Trying to pick an image...");

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.bytes != null) {
      print("📷 Image selected: ${result.files.single.name}");

      try {
        final bytes = result.files.single.bytes!;
        final fileName = DateTime.now().toIso8601String() + '.jpg';

        print("⬆️ Uploading as: covers/$fileName");

        await Supabase.instance.client.storage
            .from('book_covers')
            .uploadBinary('covers/$fileName', bytes);

        final imageURL = Supabase.instance.client.storage
            .from('book_covers')
            .getPublicUrl('covers/$fileName');

        print(" Uploaded. Image URL: $imageURL");

        setState(() {
          _imageURL = imageURL;
        });

      } catch (e) {
        print(" Upload failed: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Image upload failed: $e")),
        );
      }
    } else {
      print(" No image selected.");
    }
  }


  void addNewBook({dynamic id, Map<String, dynamic>? currentBook}) {
    if (currentBook != null) {
      _titleController.text = currentBook['Title'] ?? '';
      _authorController.text = currentBook['Author'] ?? '';
      _descriptionController.text = currentBook['Description'] ?? '';
      _genreController.text = currentBook['Genre'] ?? '';
      _imageURL = currentBook['ImageURL'] ?? '';
    } else {
      _titleController.clear();
      _authorController.clear();
      _descriptionController.clear();
      _genreController.clear();
      _imageURL = '';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(currentBook != null ? 'Edit Book' : 'Add Book'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _titleController, decoration: InputDecoration(labelText: 'Title')),
              TextField(controller: _authorController, decoration: InputDecoration(labelText: 'Author')),
              TextField(controller: _descriptionController, decoration: InputDecoration(labelText: 'Description')),
              TextField(controller: _genreController, decoration: InputDecoration(labelText: 'Genre')),
              SizedBox(height: 10),
              _imageURL.isNotEmpty
                  ? Image.network(_imageURL, height: 100)
                  : Text('No image selected'),
              TextButton.icon(
                onPressed: pickImage,
                icon: Icon(Icons.image),
                label: Text('Pick Cover Image'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                if (currentBook != null) {
                  await booksDB.updateBook(
                    bookID: id,
                    title: _titleController.text,
                    author: _authorController.text,
                    description: _descriptionController.text,
                    genre: _genreController.text,
                    imageURL: _imageURL,
                  );
                } else {
                  await booksDB.createBook(
                    title: _titleController.text,
                    author: _authorController.text,
                    description: _descriptionController.text,
                    genre: _genreController.text,
                    imageURL: _imageURL,
                  );
                }
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text("Error: $e")));
              }
            },
            child: Text('Save'),
          )
        ],
      ),
    );
  }

  void deleteBook(dynamic id) async {
    try {
      await booksDB.deleteBook(id);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Deletion done")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.brown,
        title: Text('Books'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.brightness_6),
            tooltip: 'Toggle Dark Mode',
            onPressed: () {
              themeNotifier.value = themeNotifier.value == ThemeMode.light
                  ? ThemeMode.dark
                  : ThemeMode.light;
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addNewBook(),
        child: Icon(Icons.add),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'Images/934063.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search by title, author, or genre',
                        hintStyle: TextStyle(color: Colors.white70),
                        prefixIcon: Icon(Icons.search, color: Colors.white),
                        filled: true,
                        fillColor: Colors.black26,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: booksDB.table.stream(primaryKey: ['id']),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return Center(child: CircularProgressIndicator());

                        allBooks = snapshot.data!;
                        filteredBooks = _searchController.text.isEmpty
                            ? allBooks
                            : filteredBooks;

                        return ListView.builder(
                          itemCount: filteredBooks.length,
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index];
                            final id = book['id'];
                            final title = book['Title'] ?? '';
                            final author = book['Author'] ?? '';
                            final genre = book['Genre'] ?? '';
                            final image = book['ImageURL'];

                            return Card(
                              color: Colors.white70,
                              child: ListTile(
                                leading: image != null && image != ''
                                    ? Image.network(image, width: 50, height: 50, fit: BoxFit.cover)
                                    : Icon(Icons.book),
                                title: Text(title),
                                subtitle: Text('$author • $genre'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => deleteBook(id),
                                      icon: Icon(Icons.delete),
                                    ),
                                    IconButton(
                                      onPressed: () => addNewBook(id: id, currentBook: book),
                                      icon: Icon(Icons.edit),
                                    ),
                                  ],
                                ),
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
          ),
        ],
      ),
    );
  }
}
