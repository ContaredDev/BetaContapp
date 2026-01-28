import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../screens/payment_edit_screen.dart';
import '../screens/main_screen.dart';
import '../widgets/bottom_nav_bar.dart'; // 👈 Import nav bar
import 'package:intl/intl.dart';

class PaymentListScreen extends StatefulWidget {
  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Provider.of<PaymentProvider>(context, listen: false)
        .fetchPaymentsByNIT());
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.pushReplacementNamed(context, '/main');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text("Pagos registrados")),
        body: paymentProvider.isLoading
            ? Center(child: CircularProgressIndicator())
            : paymentProvider.payments.isEmpty
                ? Center(child: Text("No hay pagos registrados."))
                : ListView.builder(
                    itemCount: paymentProvider.payments.length,
                    itemBuilder: (context, index) {
                      final payment = paymentProvider.payments[index];
                      return Card(
                        margin:
                            EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: ListTile(
                          title: Text(payment['categoria']),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  'Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(payment['fecha']))}'),
                              Text('Valor: \$${payment['valor']}'),
                              if (payment['descripcion'] != null &&
                                  payment['descripcion']
                                      .toString()
                                      .trim()
                                      .isNotEmpty)
                                Text(
                                  '📝 ${payment['descripcion']}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Icon(Icons.payment),
                          onTap: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PaymentEditScreen(payment: payment),
                              ),
                            );

                            if (updated == true) {
                              await paymentProvider.fetchPaymentsByNIT();
                            }
                          },
                        ),
                      );
                    },
                  ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.orange,
          shape: CircleBorder(),
          child: Icon(Icons.camera_alt, size: 30, color: Colors.white),
          onPressed: () {
            Navigator.pushNamed(context, '/main');
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavBar(
          selectedIndex: 4, // 🧭 Marca como activa la pestaña de pagos
          onItemTapped: (int index) {
            final mainScreenState =
                context.findAncestorStateOfType<MainScreenState>();
            if (mainScreenState != null) {
              mainScreenState.changeScreen(index);
            } else {
              Navigator.pushReplacementNamed(context, '/main');
            }
          },
        ),
      ),
    );
  }
}
