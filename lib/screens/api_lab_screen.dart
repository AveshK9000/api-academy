import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiLabScreen extends StatefulWidget {
  const ApiLabScreen({super.key});
  @override State<ApiLabScreen> createState() => _ApiLabScreenState();
}
class _ApiLabScreenState extends State<ApiLabScreen> {
  final url = TextEditingController(text: 'https://jsonplaceholder.typicode.com/posts/1');
  String method = 'GET';
  String response = '';
  int? status;
  int? elapsed;
  bool loading = false;
  String? error;
  Map<String, String> headers = {};
  @override void dispose() { url.dispose(); super.dispose(); }

  Future<void> send() async {
    FocusScope.of(context).unfocus();
    Uri uri;
    try {
      uri = Uri.parse(url.text.trim());
      if (!uri.hasScheme || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) throw const FormatException('Enter a valid HTTP or HTTPS URL.');
    } catch (e) { setState(() => error = e.toString()); return; }
    setState(() { loading = true; error = null; response = ''; status = null; });
    final watch = Stopwatch()..start();
    try {
      final client = http.Client();
      try {
        final request = http.Request(method, uri);
        request.headers.addAll(headers);
        final streamed = await client.send(request).timeout(const Duration(seconds: 20));
        final result = await http.Response.fromStream(streamed).timeout(const Duration(seconds: 20));
        watch.stop();
        setState(() { status = result.statusCode; response = result.body; headers = result.headers; elapsed = watch.elapsedMilliseconds; loading = false; });
      } finally { client.close(); }
    } catch (e) {
      watch.stop();
      setState(() { error = e.toString(); elapsed = watch.elapsedMilliseconds; loading = false; });
    }
  }

  String formattedBody() {
    try { return const JsonEncoder.withIndent('  ').convert(jsonDecode(response)); } catch (_) { return response.isEmpty ? '(empty response body)' : response; }
  }

  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
    const Text('API Lab', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    const Text('Build a request. Send it. Inspect what comes back.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 16),
    Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(children: [
      Row(children: [
        SizedBox(width: 105, child: DropdownButtonFormField<String>(value: method, decoration: const InputDecoration(labelText: 'Method'), items: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'HEAD'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: loading ? null : (v) => setState(() => method = v ?? 'GET'))),
        const SizedBox(width: 9),
        Expanded(child: TextField(controller: url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Request URL'))),
      ]),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: loading ? null : send, icon: loading ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send), label: Text(loading ? 'Sending request…' : 'Send request'))),
    ]))),
    const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('Only call APIs you own or are allowed to test. Never paste passwords, private tokens, or personal data here. Requests go directly from this device.', style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4)))),
    if (error != null) Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(error!, style: const TextStyle(color: Colors.orangeAccent)))),
    if (status != null) ...[
      const SizedBox(height: 14),
      Row(children: [const Text('RESPONSE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)), const Spacer(), Text(status.toString() + '  •  ' + (elapsed ?? 0).toString() + ' ms', style: const TextStyle(color: Color(0xFF8BE0CE), fontWeight: FontWeight.bold))]),
      const SizedBox(height: 9),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: SelectableText(formattedBody(), style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5)))),
      const Text('RESPONSE HEADERS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1, color: Color(0xFFBDAAFF))),
      Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: headers.entries.map((e) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(e.key + ': ' + e.value, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)))).toList()))),
    ],
    const SizedBox(height: 18),
    const Text('TRY A SAFE DEMO', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1, color: Color(0xFFBDAAFF))),
    OutlinedButton(onPressed: loading ? null : () => setState(() { method = 'GET'; url.text = 'https://jsonplaceholder.typicode.com/posts'; }), child: const Text('Fetch a list of posts')),
    OutlinedButton(onPressed: loading ? null : () => setState(() { method = 'GET'; url.text = 'https://jsonplaceholder.typicode.com/users/1'; }), child: const Text('Fetch a sample user')),
  ]);
}
