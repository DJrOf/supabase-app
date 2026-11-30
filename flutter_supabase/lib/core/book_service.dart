import 'package:flutter_supabase/models/book_image.dart';
import 'package:flutter_supabase/models/book_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Book>> fecthBooksForCurrentUser() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return [];
    }

    final response = await _client
        .from('books')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (response as List).map((book) => Book.fromMap(book)).toList();
  }

  Future<void> createBook(Book book) async {
    final response = await _client.from('books').insert(book.toMap()).select();
    print("inserimento del libro $response");
  }

  Future<void> updateBook(Book book) async {
    await _client.from('books').update(book.toMap()).eq('id', book.id);
  }

  Future<void> deleteBook(String bookId) async {
    await _client.from('books').delete().eq('id', bookId);
  }

  Future<List<Book>> fecthBooks() async {
    try {
      final response = await _client
          .from('books')
          .select('*, book_images (id, book_id, image_url)')
          .order('created_at', ascending: false);

      final data = response as List;
      return data.map((map) {
        final images = (map['book_images'] as List<dynamic>?)
            ?.map((img) => BookImage.fromMap(img as Map<String, dynamic>))
            .toList();
        return Book.fromMap(map as Map<String, dynamic>, images: images);
      }).toList();
    } catch (e) {
      // fallback se la relazione book_images non è configurata
      print('fecthBooks con immagini fallito, fallback senza join: $e');
      final response = await _client
          .from('books')
          .select()
          .order('created_at', ascending: false);
      return (response as List)
          .map((map) => Book.fromMap(map as Map<String, dynamic>))
          .toList();
    }
  }
}

