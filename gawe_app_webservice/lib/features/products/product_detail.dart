import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:coba_1/services/api_service.dart';

class ProductDetailPage extends StatefulWidget {
  final int id;
  const ProductDetailPage({Key? key, required this.id}) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  Map? _product;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  void fetch() async {
    setState(() => _loading = true);
    final res = await ApiService.get('/products/${widget.id}');
    if (res.statusCode == 200) {
      setState(() => _product = jsonDecode(res.body));
    }
    setState(() => _loading = false);
  }

  void _delete() async {
    final res = await ApiService.delete('/products/${widget.id}');
    if (res.statusCode == 200) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Delete failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _product == null
          ? const Center(child: Text('Not found'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _product!['name'] ?? '',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(_product!['description'] ?? ''),
                  const SizedBox(height: 8),
                  Text('Price: ${_product!['price'] ?? 0}'),
                  const Spacer(),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed('/products/${widget.id}/edit'),
                        child: const Text('Edit'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _delete,
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
