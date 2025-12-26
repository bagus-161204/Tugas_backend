import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:coba_1/services/api_service.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({Key? key}) : super(key: key);

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List _items = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  void fetch() async {
    setState(() => _loading = true);
    final res = await ApiService.get('/products');
    if (res.statusCode == 200) {
      setState(() => _items = jsonDecode(res.body));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final p = _items[i];
                return ListTile(
                  title: Text(p['name'] ?? ''),
                  subtitle: Text(p['description'] ?? ''),
                  onTap: () =>
                      Navigator.of(context).pushNamed('/products/${p['id']}'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/products/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
