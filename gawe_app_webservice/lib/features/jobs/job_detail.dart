import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:coba_1/services/api_service.dart';
import 'package:coba_1/features/jobs/review_form.dart';

class JobDetailPage extends StatefulWidget {
  final int id;
  const JobDetailPage({Key? key, required this.id}) : super(key: key);

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  Map? _job;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  void fetch() async {
    setState(() => _loading = true);
    final res = await ApiService.get('/jobs/${widget.id}');
    if (res.statusCode == 200) {
      setState(() => _job = jsonDecode(res.body));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _job == null
          ? const Center(child: Text('Not found'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _job!['title'] ?? '',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(_job!['user']?['name'] ?? ''),
                  const SizedBox(height: 8),
                  Text(_job!['description'] ?? ''),
                  const SizedBox(height: 16),
                  const Text('Comments', style: TextStyle(fontSize: 18)),
                  Expanded(
                    child: ListView.builder(
                      itemCount: (_job!['reviews'] ?? []).length,
                      itemBuilder: (context, i) {
                        final r = _job!['reviews'][i];
                        return ListTile(
                          title: Text(r['user']?['name'] ?? 'Anonymous'),
                          subtitle: Text(r['comment'] ?? ''),
                        );
                      },
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final ok = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReviewFormPage(jobId: widget.id),
                        ),
                      );
                      if (ok == true) fetch();
                    },
                    child: const Text('Add Comment'),
                  ),
                ],
              ),
            ),
    );
  }
}
