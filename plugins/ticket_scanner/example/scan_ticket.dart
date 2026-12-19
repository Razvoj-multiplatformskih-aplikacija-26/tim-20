import 'package:flutter/material.dart';
import 'package:ticket_scanner/ticket_scanner.dart';
import 'package:use_cases/use_cases.dart';

void main() => runApp(const MaterialApp(home: ScannerDemo()));

class ScannerDemo extends StatefulWidget {
  const ScannerDemo({super.key});

  @override
  State<ScannerDemo> createState() => _ScannerDemoState();
}

class _ScannerDemoState extends State<ScannerDemo> {
  final TicketScanner scanner = const PlatformTicketScanner();
  String message = 'Usmeri kameru ka QR kodu karte.';
  bool scanning = false;

  Future<void> scan() async {
    setState(() => scanning = true);
    final result = await scanner.scan();
    if (!mounted) return;
    setState(() {
      scanning = false;
      message = switch (result) {
        TicketScanned(:final code) => 'Očitana karta: $code',
        TicketScanCancelled() => 'Skeniranje je otkazano.',
        TicketScanPermissionDenied() => 'Dozvoli pristup kameri u podešavanjima uređaja.',
        TicketScannerUnavailable() => 'Kamera za skeniranje nije dostupna na ovom uređaju.',
      };
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Provera QR skenera')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          FilledButton(onPressed: scanning ? null : scan, child: const Text('Skeniraj kartu')),
        ],
      ),
    ),
  );
}
