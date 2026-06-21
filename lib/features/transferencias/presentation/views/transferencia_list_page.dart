import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../activos/domain/entities/activo.dart';
import '../../../activos/presentation/providers/activo_providers.dart';
import '../../../sucursales/domain/entities/sucursal.dart';
import '../../../sucursales/presentation/providers/sucursal_providers.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';
import '../viewmodels/transferencia_viewmodel.dart';
import '../../domain/entities/transferencia.dart';

class TransferenciaListPage extends ConsumerWidget {
  const TransferenciaListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transferenciaViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final currentUser = ref.watch(currentUserProvider);
    final canCreate = currentUser?.hasPermission('CREAR_TRANSFERENCIAS') ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transferencias'),
        leading: MediaQuery.of(context).size.width <= 768
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              )
            : null,
        actions: [
          if (canCreate)
            TextButton.icon(
              onPressed: () => _showCrearTransferenciaDialog(context, ref),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Nueva Transferencia'),
            ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64,
                          color: Theme.of(context).colorScheme.error),
                      const SizedBox(height: 16),
                      Text(state.errorMessage!,
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                )
              : state.transferencias.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.swap_horiz, size: 64,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No hay transferencias registradas',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (canCreate)
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _showCrearTransferenciaDialog(context, ref),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Nueva Transferencia'),
                            ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.transferencias.length,
                      itemBuilder: (context, index) {
                        final t = state.transferencias[index];
                        return _buildTransferenciaCard(context, t, isDark);
                      },
                    ),
    );
  }

  Widget _buildTransferenciaCard(BuildContext context, Transferencia t, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(Icons.swap_horiz, size: 18,
                      color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.nombreActivo,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(t.fechaTransferencia),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSucursalChip(
                    'Origen',
                    t.nombreSucursalOrigen,
                    Colors.orange.shade600,
                    isDark,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward, size: 18,
                      color: isDark
                          ? Colors.grey.shade500
                          : Colors.grey.shade400),
                ),
                Expanded(
                  child: _buildSucursalChip(
                    'Destino',
                    t.nombreSucursalDestino,
                    Colors.green.shade600,
                    isDark,
                  ),
                ),
              ],
            ),
            if (t.observaciones != null && t.observaciones!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                t.observaciones!,
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSucursalChip(
      String label, String nombre, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            nombre,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  void _showCrearTransferenciaDialog(BuildContext context, WidgetRef ref) {
    final isDark = ref.read(themeProvider) == ThemeMode.dark;
    final currentUser = ref.read(currentUserProvider);
    final currentUserId = currentUser?.idUsuario ?? '';

    List<Activo>? activos;
    List<Sucursal>? sucursales;
    Activo? activoSeleccionado;
    String? idSucursalOrigen;
    String? idSucursalDestino;
    final observacionesController = TextEditingController();
    bool isLoadingActivos = true;
    bool isLoadingSucursales = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Load activos on first build
          if (activos == null) {
            isLoadingActivos = true;
            ref.read(getActivosUseCaseProvider)(NoParams()).then((result) {
              result.fold(
                (_) {},
                (list) {
                  setState(() {
                    activos = list;
                    isLoadingActivos = false;
                  });
                },
              );
            });
          }

          return AlertDialog(
            title: const Text('Nueva Transferencia'),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: activoSeleccionado?.idActivo,
                      decoration: const InputDecoration(
                          labelText: 'Seleccionar Activo'),
                      items: isLoadingActivos
                          ? []
                          : (activos ?? []).map((a) {
                              return DropdownMenuItem(
                                value: a.idActivo,
                                child: Text(a.nombreDelActivo),
                              );
                            }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final activo =
                              activos?.firstWhere((a) => a.idActivo == val);
                          if (activo != null) {
                            setState(() {
                              activoSeleccionado = activo;
                              idSucursalOrigen = null;
                              idSucursalDestino = null;
                              sucursales = null;
                              isLoadingSucursales = true;
                            });

                            ref
                                .read(getSucursalesByEmpresaUseCaseProvider)(
                                    activo.idEmpresa)
                                .then((result) {
                              result.fold(
                                (_) {},
                                (list) {
                                  setState(() {
                                    sucursales = list;
                                    isLoadingSucursales = false;
                                  });
                                },
                              );
                            });
                          }
                        }
                      },
                    ),
                    if (isLoadingActivos)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    if (activoSeleccionado != null) ...[
                      const SizedBox(height: 20),
                      // Source branch
                      DropdownButtonFormField<String>(
                        value: idSucursalOrigen,
                        decoration: const InputDecoration(
                            labelText: 'Sucursal Origen'),
                        items: isLoadingSucursales
                            ? []
                            : (sucursales ?? [])
                                .where((s) =>
                                    activoSeleccionado!.idSucursal
                                        .contains(s.id))
                                .map((s) {
                                return DropdownMenuItem(
                                  value: s.id,
                                  child: Text(s.nombre),
                                );
                              }).toList(),
                        onChanged: (val) {
                          setState(() => idSucursalOrigen = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      // Destination branch
                      DropdownButtonFormField<String>(
                        value: idSucursalDestino,
                        decoration: const InputDecoration(
                            labelText: 'Sucursal Destino'),
                        items: isLoadingSucursales
                            ? []
                            : (sucursales ?? [])
                                .where((s) =>
                                    !activoSeleccionado!.idSucursal
                                        .contains(s.id))
                                .map((s) {
                                return DropdownMenuItem(
                                  value: s.id,
                                  child: Text(s.nombre),
                                );
                              }).toList(),
                        onChanged: (val) {
                          setState(() => idSucursalDestino = val);
                        },
                      ),
                      if (isLoadingSucursales)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: observacionesController,
                        decoration: const InputDecoration(
                          labelText: 'Observaciones (opcional)',
                        ),
                        maxLines: 2,
                      ),
                    ],
                    if (activoSeleccionado != null &&
                        !isLoadingSucursales) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, size: 16,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'El activo se moverá de la sucursal origen a la destino.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: activoSeleccionado != null &&
                        idSucursalOrigen != null &&
                        idSucursalDestino != null &&
                        idSucursalOrigen != idSucursalDestino
                    ? () async {
                        final nombreSucursalOrigen = sucursales
                            ?.firstWhere((s) => s.id == idSucursalOrigen)
                            .nombre;
                        final nombreSucursalDestino = sucursales
                            ?.firstWhere((s) => s.id == idSucursalDestino)
                            .nombre;

                        await ref
                            .read(transferenciaViewModelProvider.notifier)
                            .createTransferencia(
                              idActivo: activoSeleccionado!.idActivo,
                              idSucursalOrigen: idSucursalOrigen!,
                              idSucursalDestino: idSucursalDestino!,
                              nombreActivo:
                                  activoSeleccionado!.nombreDelActivo,
                              nombreSucursalOrigen: nombreSucursalOrigen ?? '',
                              nombreSucursalDestino:
                                  nombreSucursalDestino ?? '',
                              idUsuario: currentUserId,
                              observaciones:
                                  observacionesController.text.trim(),
                            );

                        if (context.mounted) Navigator.pop(context);
                      }
                    : null,
                child: const Text('Realizar Transferencia'),
              ),
            ],
          );
        },
      ),
    );
  }
}
