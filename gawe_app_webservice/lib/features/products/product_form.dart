import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:coba_1/services/api_service.dart';

class ProductFormPage extends StatefulWidget {
  final int? id; // null means new
  const ProductFormPage({Key? key, this.id}) : super(key: key);

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) fetch();
  }

  void fetch() async {
    setState(() => _loading = true);
    final res = await ApiService.get('/products/${widget.id}');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      _name.text = data['name'] ?? '';
      _desc.text = data['description'] ?? '';
      _price.text = (data['price'] ?? '').toString();
    }
    setState(() => _loading = false);
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final body = {
      'name': _name.text,
      'description': _desc.text,
      'price': double.tryParse(_price.text) ?? 0,
    };
    late final res;
    if (widget.id == null) {
      res = await ApiService.post('/products', body);
    } else {
      res = await ApiService.put('/products/${widget.id}', body);
    }

    setState(() => _loading = false);
    if (res.statusCode == 200 || res.statusCode == 201) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Save failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'New Product' : 'Edit Product'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) =>
                          v != null && v.isNotEmpty ? null : 'Required',
                    ),
                    TextFormField(
                      controller: _desc,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    TextFormField(
                      controller: _price,
                      decoration: const InputDecoration(labelText: 'Price'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
