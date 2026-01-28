import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/receipt_provider.dart';
import 'receipt_edit_screen.dart';
import 'package:intl/intl.dart';

class ReceiptListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final receiptProvider = Provider.of<ReceiptProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Transacciones de la Empresa")),
      body: receiptProvider.isLoading
          ? Center(child: CircularProgressIndicator())
          : receiptProvider.receipts.isEmpty
              ? Center(child: Text("No hay transacciones registradas."))
              : ListView.builder(
                  itemCount: receiptProvider.receipts.length,
                  itemBuilder: (context, index) {
                    final receipt = receiptProvider.receipts[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: ListTile(
                        title: Text(receipt['descripcion']),
                        subtitle: Text(
                          'Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(receipt['fecha_compra']))}\n'
                          'Valor Total: \$${receipt['valor_total']}',
                        ),
                        trailing: Icon(Icons.receipt),
                        onTap: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditReceiptScreen(receipt: receipt),
                            ),
                          );

                          if (updated == true) {
                            // Si regresó con cambios, actualizamos la lista
                            await receiptProvider.fetchReceiptsByNIT();
                          }
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await receiptProvider.fetchReceiptsByNIT();
        },
        tooltip: 'Actualizar',
        child: Icon(Icons.refresh),
      ),
    );
  }
}
