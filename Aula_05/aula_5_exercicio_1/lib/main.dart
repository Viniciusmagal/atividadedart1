import 'package:flutter/material.dart';

Future<String> fetchRole() => Future.delayed(const Duration(milliseconds: 500), () => 'administrator');
Future<int> fetchLoginAmount() => Future.delayed(const Duration(milliseconds: 500), () => 42);

Future<String> reportUserRole() async {
  final role = await fetchRole();
  return 'User role: $role';
}
Future<String> reportLogins() async {
  final logins = await fetchLoginAmount();
  return 'Total number of logins: $logins';
}

void main() => runApp(const MaterialApp(home: AsyncDemo()));
class AsyncDemo extends StatefulWidget {
  const AsyncDemo({super.key});
  @override
  State<AsyncDemo> createState() => _AsyncDemoState();
}
class _AsyncDemoState extends State<AsyncDemo> {
  String output = 'Clique para executar as duas tarefas assíncronas.';
  bool loading = false;
  Future<void> execute() async {
    setState(() { loading = true; output = 'Aguardando resultados...'; });
    final role = await reportUserRole();
    final logins = await reportLogins();
    if (!mounted) return;
    setState(() { output = '$role\n$logins'; loading = false; });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Atividade 1 — async / await')),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, children: [Text(output, textAlign: TextAlign.center),
      const SizedBox(height: 20), if (loading) const CircularProgressIndicator(),
      ElevatedButton(onPressed: loading ? null : execute, child: const Text('Executar'))]))));
}
