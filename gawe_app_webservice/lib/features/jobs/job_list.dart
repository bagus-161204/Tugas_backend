import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:coba_1/services/api_service.dart';

class JobListPage extends StatefulWidget {
  const JobListPage({Key? key}) : super(key: key);

  @override
  State<JobListPage> createState() => _JobListPageState();
}

class _JobListPageState extends State<JobListPage> {
  List _items = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  void fetch() async {
    setState(() => _loading = true);
    final res = await ApiService.get('/jobs');
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      // Handle Laravel Resource pagination: { data: [...], meta: {...} }
      if (body is Map && body['data'] != null) {
        setState(() => _items = body['data']);
      } else if (body is List) {
        setState(() => _items = body);
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jobs')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final p = _items[i];
                return ListTile(
                  title: Text(p['title'] ?? ''),
                  subtitle: Text(p['user']?['name'] ?? ''),
                  onTap: () =>
                      Navigator.of(context).pushNamed('/jobs/${p['id']}'),
                );
              },
            ),
    );
  }
}
