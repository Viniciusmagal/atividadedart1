import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: HttpDemo()));
class HttpDemo extends StatefulWidget {
  const HttpDemo({super.key});
  @override
  State<HttpDemo> createState() => _HttpDemoState();
}
class _HttpDemoState extends State<HttpDemo> {
  final id = TextEditingController(text: '1');
  final title = TextEditingController(text: 'Título de exemplo');
  final body = TextEditingController(text: 'Conteúdo enviado pelo Flutter');
  final client = http.Client();
  bool loading = false;
  String result = 'Selecione uma operação HTTP.';
  final base = 'https://jsonplaceholder.typicode.com/posts';

  @override
  void dispose() { id.dispose(); title.dispose(); body.dispose(); client.close(); super.dispose(); }

  Future<void> request(String method) async {
    final postId = int.tryParse(id.text);
    if (postId == null || postId <= 0) {
      setState(() => result = 'Informe um ID inteiro positivo.');
      return;
    }
    setState(() { loading = true; result = 'Carregando $method...'; });
    try {
      final url = Uri.parse(method == 'GET LISTA' || method == 'POST' ? base : '$base/$postId');
      final payload = jsonEncode({'userId': 1, 'title': title.text, 'body': body.text});
      late http.Response response;
      switch (method) {
        case 'GET': response = await client.get(url).timeout(const Duration(seconds: 15)); break;
        case 'GET LISTA': response = await client.get(url).timeout(const Duration(seconds: 15)); break;
        case 'POST': response = await client.post(url, headers: {'Content-Type': 'application/json; charset=UTF-8'}, body: payload).timeout(const Duration(seconds: 15)); break;
        case 'PUT': response = await client.put(url, headers: {'Content-Type': 'application/json; charset=UTF-8'}, body: jsonEncode({'id': postId, 'userId': 1, 'title': title.text, 'body': body.text})).timeout(const Duration(seconds: 15)); break;
        case 'DELETE': response = await client.delete(url).timeout(const Duration(seconds: 15)); break;
        default: throw ArgumentError('Operação desconhecida');
      }
      if (!mounted) return;
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
      setState(() => result = 'HTTP ${response.statusCode} — $method\n\n$pretty');
    } catch (error) {
      if (!mounted) return;
      setState(() => result = 'Falha na requisição: $error');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Atividade 3 — HTTP CRUD')),
    body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      TextField(controller: id, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ID do post')),
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Título')),
      TextField(controller: body, decoration: const InputDecoration(labelText: 'Conteúdo')),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: ['GET', 'GET LISTA', 'POST', 'PUT', 'DELETE']
        .map((method) => ElevatedButton(onPressed: loading ? null : () => request(method), child: Text(method))).toList()),
      if (loading) const LinearProgressIndicator(),
      const SizedBox(height: 12),
      Expanded(child: Container(width: double.infinity, padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
        child: SingleChildScrollView(child: SelectableText(result)))),
    ])));
}
