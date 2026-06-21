import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:crud_firebase/core/theme/theme_provider.dart';
import 'package:crud_firebase/features/activos/presentation/viewmodels/activo_viewmodel.dart';
import 'package:crud_firebase/features/mantenimiento/presentation/viewmodels/mantenimiento_viewmodel.dart';
import 'package:crud_firebase/features/mantenimiento/presentation/providers/alert_service.dart';
import 'package:crud_firebase/features/mantenimiento/domain/entities/mantenimiento.dart';
import 'package:intl/intl.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetState = ref.watch(activoViewModelProvider);
    final maintenanceState = ref.watch(mantenimientoViewModelProvider);
    final alerts = ref.watch(mantenimientoAlertasProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    if (assetState.isLoading || maintenanceState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          leading: MediaQuery.of(context).size.width <= 768
              ? IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                )
              : null,
          actions: [
            IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                ref.read(themeProvider.notifier).state =
                    isDark ? ThemeMode.light : ThemeMode.dark;
              },
            ),
          ],
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final totalAssets = assetState.activos.length;
    final activeAssets =
        assetState.activos.where((a) => a.idEstadoActivo == 'HABILITADO').length;
    final maintenanceAssets =
        assetState.activos.where((a) => a.idEstadoActivo == 'MANTENIMIENTO').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard y Reportes'),
        leading: MediaQuery.of(context).size.width <= 768
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              )
            : null,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                SizedBox(
                  width: 320,
                  child: _buildMetricCard(
                    'Total Activos',
                    totalAssets.toString(),
                    Icons.inventory_2_outlined,
                    Theme.of(context).colorScheme.primary,
                    isDark,
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: _buildMetricCard(
                    'Activos Operativos',
                    activeAssets.toString(),
                    Icons.check_circle_outline,
                    Colors.green.shade600,
                    isDark,
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: _buildMetricCard(
                    'En Mantenimiento',
                    maintenanceAssets.toString(),
                    Icons.build_outlined,
                    Colors.orange.shade600,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 800;
                return Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _buildCostBarChart(
                        context,
                        maintenanceState.todosMantenimientos,
                        isDark,
                      ),
                    ),
                    if (isWide) const SizedBox(width: 24),
                    if (!isWide) const SizedBox(height: 24),
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _buildStatusPieChart(
                        context,
                        activeAssets,
                        maintenanceAssets,
                        isDark,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _generateAndPrintPDF(
                  assetState.activos, maintenanceState.todosMantenimientos),
              icon: const Icon(Icons.picture_as_pdf, size: 20),
              label: const Text('Exportar Reporte a PDF'),
            ),
            const SizedBox(height: 32),
            _buildAlertsSection(context, alerts, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostBarChart(
    BuildContext context,
    List<Mantenimiento> jobs,
    bool isDark,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final Map<String, Map<String, double>> monthlyCosts = {};
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final targetDate = DateTime(now.year, now.month - i, 1);
      final key = DateFormat('yyyy-MM').format(targetDate);
      monthlyCosts[key] = {'Preventivo': 0.0, 'Correctivo': 0.0};
    }

    for (final job in jobs) {
      if (job.estado == 'Finalizado') {
        final date = job.fechaCierre ?? job.fechaProgramada;
        final key = DateFormat('yyyy-MM').format(date);
        if (monthlyCosts.containsKey(key)) {
          final currentType =
              job.tipoMantenimiento == 'Preventivo' ? 'Preventivo' : 'Correctivo';
          monthlyCosts[key]![currentType] =
              (monthlyCosts[key]![currentType] ?? 0.0) + job.costoReparacion;
        }
      }
    }

    final monthKeys = monthlyCosts.keys.toList();
    final List<BarChartGroupData> barGroups = [];

    for (int index = 0; index < monthKeys.length; index++) {
      final key = monthKeys[index];
      final prevCost = monthlyCosts[key]!['Preventivo']!;
      final corrCost = monthlyCosts[key]!['Correctivo']!;

      barGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: prevCost,
              color: colorScheme.primary,
              width: 12,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            BarChartRodData(
              toY: corrCost,
              color: colorScheme.error,
              width: 12,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    final legendTextColor =
        isDark ? Colors.grey.shade300 : Colors.grey.shade700;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha(16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.bar_chart_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Costos Mensuales',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildLegendItem(
                    'Preventivo', colorScheme.primary, legendTextColor),
                const SizedBox(width: 16),
                _buildLegendItem(
                    'Correctivo', colorScheme.error, legendTextColor),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color:
                            isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${value.toInt()}',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < monthKeys.length) {
                            final date =
                                DateFormat('yyyy-MM').parse(monthKeys[idx]);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('MMM').format(date).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPieChart(
    BuildContext context,
    int active,
    int maintenance,
    bool isDark,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = active + maintenance;
    final activePercentage = total == 0 ? 0.0 : (active / total) * 100;
    final maintenancePercentage =
        total == 0 ? 0.0 : (maintenance / total) * 100;
    final activeColor = Colors.green.shade600;
    final maintenanceColor = Colors.orange.shade600;
    final legendTextColor =
        isDark ? Colors.grey.shade300 : Colors.grey.shade700;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha(16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.pie_chart_outline,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Estado de los Equipos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            color: activeColor,
                            value: active.toDouble(),
                            title: active == 0
                                ? '0%'
                                : '${activePercentage.toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          PieChartSectionData(
                            color: maintenanceColor,
                            value: maintenance.toDouble(),
                            title: maintenance == 0
                                ? '0%'
                                : '${maintenancePercentage.toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem(
                        'Operativos ($active)', activeColor, legendTextColor),
                    const SizedBox(height: 12),
                    _buildLegendItem('En Reparación ($maintenance)',
                        maintenanceColor, legendTextColor),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, Color textColor) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsSection(BuildContext context, List<MantenimientoAlerta> alerts, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;
    final List<Widget> alertWidgets = [];

    for (var alert in alerts) {
      alertWidgets.add(
        ListTile(
          leading: Icon(
            alert.esHoy ? Icons.warning_amber_rounded : Icons.info_outline,
            color: alert.esHoy
                ? colorScheme.error
                : colorScheme.primary.withValues(alpha: 0.7),
          ),
          title: Text(
            alert.titulo,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
          subtitle: Text(
            alert.mensaje,
            style: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    if (alertWidgets.isEmpty) {
      alertWidgets.add(
        ListTile(
          leading: const Icon(Icons.check_circle, color: Colors.green),
          title: Text(
            'Todo está en orden',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
          subtitle: Text(
            'No hay alertas críticas de mantenimiento preventivo en este momento.',
            style: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha(16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Alertas y Notificaciones',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...alertWidgets,
          ],
        ),
      ),
    );
  }

  Future<void> _generateAndPrintPDF(
      List<dynamic> assets, List<Mantenimiento> jobs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Reporte de Activos y Mantenimiento',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Resumen de Activos:',
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['Nombre', 'Modelo', 'Marca', 'Estado'],
                data: assets
                    .map(
                      (a) => [
                        a.nombreDelActivo,
                        a.modelo,
                        a.marca,
                        a.idEstadoActivo,
                      ],
                    )
                    .toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellHeight: 25,
              ),
              pw.SizedBox(height: 30),
              pw.Text(
                'Resumen de Ordenes de Trabajo Recientes:',
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: [
                  'Tipo',
                  'Proveedor',
                  'Estado',
                  'Costo (\$)',
                  'Tiempo (h)',
                  'Programada',
                ],
                data: jobs
                    .map(
                      (j) => [
                        j.tipoMantenimiento,
                        j.nombreProveedor,
                        j.estado,
                        j.costoReparacion.toStringAsFixed(2),
                        j.tiempoEjecucion.toStringAsFixed(1),
                        j.fechaProgramada.toString().split(' ')[0],
                      ],
                    )
                    .toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellHeight: 25,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Reporte_Activos.pdf',
    );
  }
}
