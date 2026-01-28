import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sale_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class SalesScreen extends StatefulWidget {
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  @override
  void initState() {
    super.initState();
    // 🔁 Llamamos al provider automáticamente
    Future.microtask(
        () => Provider.of<SalesProvider>(context, listen: false).fetchSales());
  }

  @override
  Widget build(BuildContext context) {
    final salesProvider = Provider.of<SalesProvider>(context);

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
        appBar: AppBar(title: Text("Ventas del Mes")),
        body: salesProvider.isLoading
            ? Center(child: CircularProgressIndicator())
            : salesProvider.data == null
                ? Center(child: Text("No hay datos de ventas disponibles."))
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Gráfico de barras con fl_chart
                        SizedBox(
                          height: 250,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              barGroups: salesProvider.semanas
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final index = entry.key;
                                final semana = entry.value;
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: (semana['valor'] as num).toDouble(),
                                      color: Colors.orange,
                                      width: 18,
                                    ),
                                  ],
                                );
                              }).toList(),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final label = salesProvider
                                          .semanas[value.toInt()]['label'];
                                      return Text(label,
                                          style: TextStyle(fontSize: 10));
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                topTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                              ),
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(show: false),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Resumen Semanal",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        SizedBox(height: 10),
                        ...salesProvider.semanas.map(
                          (semana) => ListTile(
                            title: Text(semana['label']),
                            trailing:
                                Text("\$${semana['valor'].toStringAsFixed(0)}"),
                          ),
                        ),
                        Divider(),
                        ListTile(
                          title: Text(
                            "Total del Mes",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: Text(
                            "\$${salesProvider.total.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
