import 'package:flutter/material.dart';
import 'package:flutter_supabase/viewmodel/auth_view_model.dart';
import 'package:flutter_supabase/viewmodel/book_view_model.dart';
import 'package:flutter_supabase/views/add_book_view.dart';
import 'package:flutter_supabase/views/auth/login_view.dart';
import 'package:flutter_supabase/views/book_detail_view.dart';
import 'package:flutter_supabase/views/widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookViewModel>(context, listen: false).loadAllBooks();
    });
  }

  Future<void> _openAddBook() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddBookView()),
    );
    if (!mounted) return;
    await Provider.of<BookViewModel>(context, listen: false).loadAllBooks();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    final bookVM = Provider.of<BookViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("SupabaseApp"),
        actions: [
          IconButton(
            onPressed: () async {
              await vm.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginView()),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: _openAddBook,
              child: const Text("aggiungi un libro"),
            ),
          ),
          Expanded(
            child: bookVM.isLoading
                ? const Center(child: CircularProgressIndicator())
                : bookVM.books.isEmpty
                    ? const Center(child: Text("Nessun libro"))
                    : ListView.builder(
                        itemCount: bookVM.books.length,
                        itemBuilder: (context, index) {
                          final book = bookVM.books[index];
                          final thumb = book.images != null &&
                                  book.images!.isNotEmpty
                              ? book.images!.first.imageUrl
                              : null;
                          return ListTile(
                            leading: thumb != null
                                ? Image.network(
                                    thumb,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.menu_book),
                            title: Text(book.title),
                            subtitle: Text(book.author),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailView(book: book),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }
}
