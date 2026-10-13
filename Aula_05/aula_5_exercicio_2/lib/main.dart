import 'package:flutter/material.dart';

class UserError implements Exception {
  @override
  String toString() => 'New username is invalid';
}
Future<String> fetchNewUsername() => Future.delayed(
  const Duration(milliseconds: 500), () => throw UserError());

Future<String> changeUsername() async {
  try {
    return await fetchNewUsername();
  } catch (error) {
    return error.toString();
  }
}
void main() => runApp(const MaterialApp(home: ErrorDemo()));
class ErrorDemo extends StatefulWidget {
  const ErrorDemo({super.key});
  @override
  State<ErrorDemo> createState() => _ErrorDemoState();
}
class _ErrorDemoState extends State<ErrorDemo> {
  String result = 'Pressione o botão para simular um erro assíncrono.';
  bool loading = false;
  Future<void> run() async {
    setState(() { loading = true; result = 'Processando...'; });
    final message = await changeUsername();
    if (!mounted) return;
    setState(() { result = message; loading = false; });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Atividade 2 — try / catch')),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, children: [Text(result), const SizedBox(height: 20),
      if (loading) const CircularProgressIndicator(),
      ElevatedButton(onPressed: loading ? null : run, child: const Text('Testar tratamento de erro'))]))));
}
