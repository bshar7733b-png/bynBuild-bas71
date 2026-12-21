import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

void main() {
  runApp(const NetworkManagerApp());
}

class NetworkManagerApp extends StatelessWidget {
  const NetworkManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدير الشبكة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NetworkHomePage(),
    );
  }
}

class NetworkHomePage extends StatefulWidget {
  const NetworkHomePage({super.key});

  @override
  State<NetworkHomePage> createState() => _NetworkHomePageState();
}

class _NetworkHomePageState extends State<NetworkHomePage> {
  final TextEditingController _hostController =
      TextEditingController(text: 'example.com');

  bool _isChecking = false;
  String _statusTitle = 'جاهز للفحص';
  String _statusDetails = 'اضغط على زر الفحص لاختبار الاتصال والدقة.';
  final List<String> _logs = <String>[];

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  Future<void> _runCheck() async {
    final String host = _hostController.text.trim();
    if (host.isEmpty) {
      setState(() {
        _statusTitle = 'تنبيه';
        _statusDetails = 'يرجى إدخال اسم نطاق أو عنوان صحيح.';
      });
      return;
    }

    setState(() {
      _isChecking = true;
      _statusTitle = 'جاري الفحص...';
      _statusDetails = 'يتم التحقق من دقة النطاق: $host';
    });

    final Stopwatch stopwatch = Stopwatch()..start();
    try {
      final List<InternetAddress> addresses =
          await InternetAddress.lookup(host).timeout(const Duration(seconds: 8));
      stopwatch.stop();

      final String ips = addresses.map((InternetAddress a) => a.address).join(', ');
      final String entry = '[${_timestamp()}] $host -> $ips (${stopwatch.elapsedMilliseconds} ms)';

      if (!mounted) return;
      setState(() {
        _statusTitle = 'الاتصال متاح';
        _statusDetails = 'العناوين: $ips\nالزمن: ${stopwatch.elapsedMilliseconds} ms';
        _logs.insert(0, entry);
      });
    } on TimeoutException {
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _statusTitle = 'انتهت المهلة';
        _statusDetails = 'تجاوز الفحص المهلة المحددة للنطاق: $host';
        _logs.insert(0, '[${_timestamp()}] Timeout: $host');
      });
    } on SocketException catch (e) {
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _statusTitle = 'تعذر الوصول';
        _statusDetails = 'سبب الخطأ: ${e.message}';
        _logs.insert(0, '[${_timestamp()}] Error ($host): ${e.message}');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  String _timestamp() {
    final DateTime now = DateTime.now();
    final String h = now.hour.toString().padLeft(2, '0');
    final String m = now.minute.toString().padLeft(2, '0');
    final String s = now.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدير الشبكة'),
        actions: <Widget>[
          IconButton(
            tooltip: 'مسح السجل',
            onPressed: _logs.isEmpty
                ? null
                : () {
                    setState(() {
                      _logs.clear();
                    });
                  },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _hostController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _runCheck(),
              decoration: const InputDecoration(
                labelText: 'النطاق أو المضيف (Host)',
                hintText: 'مثال: example.com',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isChecking ? null : _runCheck,
              icon: _isChecking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.network_check),
              label: Text(_isChecking ? 'جاري الفحص...' : 'فحص الشبكة'),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _statusTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(_statusDetails),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'سجل العمليات',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _logs.isEmpty
                  ? const Center(child: Text('لا توجد سجلات بعد'))
                  : ListView.separated(
                      itemCount: _logs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.terminal, size: 18),
                          title: Text(_logs[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
