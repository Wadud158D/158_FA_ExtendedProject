import 'package:supabase_flutter/supabase_flutter.dart';

class BooksDatabase {
  final table = Supabase.instance.client.from('Books');

  Future<void> createBook({
    required String title,
    required String author,
    required String description,
    required String genre,
    required String imageURL,
  }) async {
    await table.insert({
      'Title': title,
      'Author': author,
      'Description': description,
      'Genre': genre,
      'ImageURL': imageURL,
    });
  }

  Future<void> updateBook({
    required dynamic bookID,
    required String title,
    required String author,
    required String description,
    required String genre,
    required String imageURL,
  }) async {
    await table.update({
      'Title': title,
      'Author': author,
      'Description': description,
      'Genre': genre,
      'ImageURL': imageURL,
    }).eq('id', bookID);
  }

  Future<void> deleteBook(dynamic bookID) async {
    await table.delete().eq('id', bookID);
  }
}
