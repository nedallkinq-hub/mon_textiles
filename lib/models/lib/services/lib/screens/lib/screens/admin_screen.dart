import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const String expectedAdminUid = 'T4yPgvsXS5ZJaYsSSjxkqLi7pm82';

  final _emailController =
      TextEditingController(text: 'admin.mon@sheikhzor.com');
  final _passwordController = TextEditingController();
  final _orderService = OrderService();

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (cred.user?.uid != expectedAdminUid) {
        await FirebaseAuth.instance.signOut();
        setState(() => _error = 'هذا الحساب غير مخوّل كمدير للنظام.');
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? 'فشل تسجيل الدخول.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _printInvoice(TextileOrder order) async {
    final doc = pw.Document();
    final totalMeters = order.items.fold<double>(0, (sum, i) => sum + i.meters);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              TextileOrder.companyName,
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text('Approved Phone: ${TextileOrder.approvedPhone}'),
            pw.Divider(),
            pw.Text('Order ID: ${order.id ?? '-'}'),
            pw.Text('Customer: ${order.customerName}'),
            pw.Text('Phone: ${order.customerPhone}'),
            pw.Text('Status: ${order.status}'),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              headers: ['Fabric', 'Meters', 'Notes'],
              data: order.items
                  .map((item) => [
                        item.fabricName,
                        item.meters.toString(),
                        item.notes ?? '-',
                      ])
                  .toList(),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Total Meters: $totalMeters',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnap) {
          final user = authSnap.data;
          final isAuthorized = user != null && user.uid == expectedAdminUid;

          if (!isAuthorized) {
            return Scaffold(
              appBar: AppBar(title: const Text('دخول الإدارة - MON TEXTILES')),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _signIn,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('تسجيل الدخول'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('إدارة الطلبات والفواتير'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => FirebaseAuth.instance.signOut(),
                ),
              ],
            ),
            body: StreamBuilder<List<TextileOrder>>(
              stream: _orderService.watchOrders(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final orders = snap.data ?? [];
                if (orders.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات حالياً'));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final meters =
                        order.items.fold<double>(0, (s, i) => s + i.meters);
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text('${order.customerName} (${order.status})'),
                        subtitle: Text(
                          'هاتف: ${order.customerPhone} | الإجمالي: $meters م',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.print),
                              onPressed: () => _printInvoice(order),
                            ),
                            if (order.id != null && order.status != 'completed')
                              IconButton(
                                icon: const Icon(Icons.check_circle),
                                onPressed: () => _orderService.updateOrderStatus(
                                  order.id!,
                                  'completed',
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
