import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/jwt_provider.dart';
import '../providers/finance_provider.dart';

class FinanceScreen extends StatefulWidget {
  @override
  _FinanceScreenState createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _isInitialized = false;
  bool _showThisMonth = false; //

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      final jwtProvider = Provider.of<JwtProvider>(context, listen: false);
      final financeProvider =
          Provider.of<FinanceProvider>(context, listen: false);

      if (jwtProvider.nit != null) {
        financeProvider.fetchFinanceData(jwtProvider.nit!);
      }

      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = Provider.of<FinanceProvider>(context);
    final financeData = financeProvider.financeData;
    final monthlyFinanceData = financeProvider.monthlyFinanceData;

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
        appBar: AppBar(title: Text('Indicadores Financieros')),
        body: financeProvider.isLoading
            ? Center(child: CircularProgressIndicator())
            : financeData == null
                ? Center(child: Text("No hay datos disponibles"))
                : SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Indicadores Financieros",
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16),

                          // 🔘 Toggle entre Al Corte y Este Mes
                          ToggleButtons(
                            isSelected: [
                              _showThisMonth == false,
                              _showThisMonth == true
                            ],
                            onPressed: (index) {
                              setState(() {
                                _showThisMonth = index == 1;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            selectedColor: Colors.white,
                            fillColor: Theme.of(context).primaryColor,
                            color: Colors.black87,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: Text("Al Corte"),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: Text("Este Mes"),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // 🔁 Muestra datos según la selección
                          if (!_showThisMonth) ...[
                            _buildFinanceRow(
                              "Ingresos Totales",
                              financeData["ingresosCorte"],
                              Colors.green,
                              "Gastos y Costos Totales",
                              financeData["gastosCostosCorte"],
                              Colors.red,
                            ),
                            SizedBox(height: 15),
                            _buildFinanceRow(
                              "Utilidad / Pérdida",
                              financeData["utilidadCorte"],
                              Colors.green,
                              "Saldo de Renta Final",
                              financeData["saldoImpuestos"],
                              Colors.green,
                            ),
                            SizedBox(height: 15),
                            _buildFinanceRow(
                              "Saldo Estimado del IVA",
                              financeData["saldoIVA"],
                              Colors.red,
                              "Total Cartera por Cobrar",
                              financeData["totalCartera"],
                              Colors.green,
                            ),
                            SizedBox(height: 15),
                            Center(
                              child: _buildFinanceCard(
                                "Total Cartera por Pagar",
                                financeData["totalProveedoresYOtras"],
                                Colors.red,
                                fullWidth: true,
                              ),
                            ),
                          ] else if (monthlyFinanceData != null) ...[
                            _buildFinanceRow(
                              "Ingresos del Mes",
                              monthlyFinanceData["ingresosMes"],
                              Colors.green,
                              "Gastos del Mes",
                              monthlyFinanceData["gastosCostosMes"],
                              Colors.red,
                            ),
                            SizedBox(height: 15),
                            Center(
                              child: _buildFinanceCard(
                                "Utilidad del Mes",
                                monthlyFinanceData["utilidadMes"],
                                Colors.green,
                                fullWidth: true,
                              ),
                            ),
                          ] else ...[
                            SizedBox(height: 20),
                            Text("No hay datos del mes disponibles."),
                          ]
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}

/// 🔹 Formatea valores numéricos como moneda SIN decimales y con `$` adelante
String _formatCurrency(num value) {
  final format = NumberFormat("#,###", "es_CO"); // ✅ Sin decimales
  return "\$ ${format.format(value)}"; // ✅ Agregamos el $ manualmente
}

/// 🔹 Construye una fila con dos tarjetas financieras
Widget _buildFinanceRow(String title1, num value1, Color color1, String title2,
    num value2, Color color2) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      Expanded(child: _buildFinanceCard(title1, value1, color1)),
      SizedBox(width: 10),
      Expanded(child: _buildFinanceCard(title2, value2, color2)),
    ],
  );
}

/// 🔹 Construye una tarjeta con el valor formateado
Widget _buildFinanceCard(String title, num value, Color valueColor,
    {bool fullWidth = false}) {
  return Container(
    width: fullWidth ? double.infinity : null,
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 5,
            spreadRadius: 2),
      ],
    ),
    child: Column(
      children: [
        Text(
          title,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        Text(
          _formatCurrency(value), // ✅ Usa formato correcto con el $ antes
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: valueColor),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
