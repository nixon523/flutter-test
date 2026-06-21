import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../activos/presentation/viewmodels/activo_viewmodel.dart';
import '../../../proveedores/presentation/viewmodels/proveedor_viewmodel.dart';
import '../../../empresas/presentation/viewmodels/empresa_sucursal_viewmodel.dart';
import '../viewmodels/mantenimiento_viewmodel.dart';
import '../../domain/entities/mantenimiento.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../sucursales/domain/entities/sucursal.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class MantenimientoListPage extends ConsumerStatefulWidget {
  const MantenimientoListPage({super.key});

  @override
  ConsumerState<MantenimientoListPage> createState() => _MantenimientoListPageState();
}

class _MantenimientoListPageState extends ConsumerState<MantenimientoListPage> {
  String _statusFilter = 'Todos';
  String _typeFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(mantenimientoViewModelProvider.notifier).loadTodosMantenimientos();
      ref.read(activoViewModelProvider.notifier).loadActivos();
      ref.read(proveedorViewModelProvider.notifier).loadProveedores();
      ref.read(empresaSucursalViewModelProvider.notifier).loadEmpresas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mState = ref.watch(mantenimientoViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final currentUser = ref.watch(currentUserProvider);

    final filteredJobs = mState.todosMantenimientos.where((job) {
      final matchesStatus = _statusFilter == 'Todos' || job.estado == _statusFilter;
      final matchesType = _typeFilter == 'Todos' || job.tipoMantenimiento == _typeFilter;
      return matchesStatus && matchesType;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Órdenes de Trabajo (Mantenimiento)'),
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
              ref.read(themeProvider.notifier).state = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          if (currentUser?.hasPermission('CREAR_MANTENIMIENTOS') ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Nueva Orden'),
                onPressed: () => _showMaintenanceFormDialog(context),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _statusFilter,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por Estado',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Todos', 'Pendiente', 'En Proceso', 'Finalizado'].map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _statusFilter = val);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _typeFilter,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por Tipo',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Todos', 'Preventivo', 'Correctivo'].map((t) {
                      return DropdownMenuItem(value: t, child: Text(t));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _typeFilter = val);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: mState.isLoading && mState.todosMantenimientos.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : mState.errorMessage != null
                    ? Center(child: Text('Error: ${mState.errorMessage}', style: const TextStyle(color: Colors.red)))
                    : filteredJobs.isEmpty
                        ? const Center(child: Text('No se encontraron órdenes de trabajo.'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredJobs.length,
                            itemBuilder: (context, index) {
                               final job = filteredJobs[index];
                              return _buildJobCard(
                                context,
                                job,
                                canEdit: currentUser?.hasPermission('EDITAR_MANTENIMIENTOS') ?? false,
                                canDelete: currentUser?.hasPermission('ELIMINAR_MANTENIMIENTOS') ?? false,
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(
    BuildContext context,
    Mantenimiento job, {
    required bool canEdit,
    required bool canDelete,
  }) {
    final assetState = ref.watch(activoViewModelProvider);
    final asset = assetState.activos.where((a) => a.idActivo == job.idActivo).firstOrNull;
    final assetName = asset?.nombreDelActivo ?? 'Activo Desconocido';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(
          job.tipoMantenimiento == 'Preventivo' ? Icons.shield : Icons.build,
          color: job.tipoMantenimiento == 'Preventivo' ? Colors.blue : Colors.red,
        ),
        title: Text(
          '$assetName - Mantenimiento ${job.tipoMantenimiento}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            _buildStatusChip(job.estado),
            const SizedBox(width: 8),
            Text(job.fechaProgramada.toLocal().toString().split(' ')[0]),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('**Proveedor:** ${job.nombreProveedor}'),
                const SizedBox(height: 6),
                Text('**Costo de Reparación:** \$${job.costoReparacion.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                Text('**Tiempo de Ejecución:** ${job.tiempoEjecucion.toStringAsFixed(1)} horas'),
                const SizedBox(height: 6),
                Text('**Fecha Programada:** ${job.fechaProgramada.toLocal()}'),
                if (job.fechaCierre != null) ...[
                  const SizedBox(height: 6),
                  Text('**Fecha de Cierre:** ${job.fechaCierre!.toLocal()}'),
                ],
                if (canEdit || canDelete) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (canEdit)
                        IconButton(
                          icon: Icon(Icons.edit_outlined,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary),
                          onPressed: () => _showMaintenanceFormDialog(context, job: job),
                          tooltip: 'Editar orden',
                        ),
                      if (canDelete)
                        IconButton(
                          icon: Icon(Icons.delete_outline,
                              size: 18,
                              color: Theme.of(context).colorScheme.error),
                          onPressed: () => _confirmDelete(context, job),
                          tooltip: 'Eliminar orden',
                        ),
                    ],
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Finalizado':
        color = Colors.green;
        break;
      case 'En Proceso':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(
        status.toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  void _confirmDelete(BuildContext context, Mantenimiento job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Orden de Trabajo'),
        content: const Text('¿Estás seguro de que deseas eliminar esta orden de trabajo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(mantenimientoViewModelProvider.notifier).deleteMantenimiento(job.id, job.idActivo);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showMaintenanceFormDialog(BuildContext context, {Mantenimiento? job}) {
    final isEditing = job != null;
    final assetState = ref.watch(activoViewModelProvider);
    final providerState = ref.watch(proveedorViewModelProvider);

    String? selectedAssetId = isEditing ? job.idActivo : (assetState.activos.isNotEmpty ? assetState.activos.first.idActivo : null);
    String? selectedProviderId = isEditing ? job.idProveedor : (providerState.proveedores.isNotEmpty ? providerState.proveedores.first.id : null);
    String selectedType = isEditing ? job.tipoMantenimiento : 'Preventivo';
    String selectedStatus = isEditing ? job.estado : 'Pendiente';
    String? selectedSucursalId = isEditing ? job.idSucursal : null;

    final costController = TextEditingController(text: isEditing ? job.costoReparacion.toString() : '0.0');
    final timeController = TextEditingController(text: isEditing ? job.tiempoEjecucion.toString() : '0.0');
    
    DateTime selectedDate = isEditing ? job.fechaProgramada : DateTime.now();

    // Trigger loading of branches for initial asset
    if (selectedAssetId != null && !isEditing) {
      final initialAsset = assetState.activos.firstWhere((a) => a.idActivo == selectedAssetId);
      ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(initialAsset.idEmpresa);
    } else if (isEditing) {
      final editingAsset = assetState.activos.firstWhere((a) => a.idActivo == job.idActivo);
      ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(editingAsset.idEmpresa);
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final activeBranches = ref.watch(empresaSucursalViewModelProvider).sucursalesDeEmpresaSeleccionada;

          // Find current selected asset to filter branches
          final currentAsset = selectedAssetId != null 
              ? assetState.activos.firstWhere((a) => a.idActivo == selectedAssetId)
              : null;

          final assetBranches = currentAsset != null
              ? activeBranches.where((s) => currentAsset.idSucursal.contains(s.id)).toList()
              : <Sucursal>[];

          if (selectedSucursalId == null && assetBranches.isNotEmpty) {
            selectedSucursalId = assetBranches.first.id;
          }

          return AlertDialog(
            title: Text(isEditing ? 'Editar Orden de Trabajo' : 'Nueva Orden de Trabajo'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (assetState.activos.isEmpty)
                    const Text('No hay activos registrados.', style: TextStyle(color: Colors.red))
                  else
                    DropdownButtonFormField<String>(
                      value: selectedAssetId,
                      decoration: const InputDecoration(labelText: 'Activo / Equipo'),
                      items: assetState.activos.map((a) {
                        return DropdownMenuItem(value: a.idActivo, child: Text(a.nombreDelActivo));
                      }).toList(),
                      onChanged: isEditing ? null : (val) {
                        if (val != null) {
                          setState(() {
                            selectedAssetId = val;
                            selectedSucursalId = null;
                          });
                          final nextAsset = assetState.activos.firstWhere((a) => a.idActivo == val);
                          ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(nextAsset.idEmpresa);
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  if (assetBranches.isEmpty)
                    const Text('No hay sucursales disponibles para este activo.', style: TextStyle(color: Colors.red, fontSize: 12))
                  else
                    DropdownButtonFormField<String>(
                      value: selectedSucursalId,
                      decoration: const InputDecoration(labelText: 'Sucursal del Activo'),
                      items: assetBranches.map((s) {
                        return DropdownMenuItem(value: s.id, child: Text(s.nombre));
                      }).toList(),
                      onChanged: (val) => setState(() => selectedSucursalId = val),
                    ),
                  const SizedBox(height: 12),
                  if (providerState.proveedores.isEmpty)
                    const Text('No hay proveedores registrados.', style: TextStyle(color: Colors.red))
                  else
                    DropdownButtonFormField<String>(
                      value: selectedProviderId,
                      decoration: const InputDecoration(labelText: 'Proveedor'),
                      items: providerState.proveedores.map((p) {
                        return DropdownMenuItem(value: p.id, child: Text(p.nombre));
                      }).toList(),
                      onChanged: (val) => setState(() => selectedProviderId = val),
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(labelText: 'Tipo de Mantenimiento'),
                    items: ['Preventivo', 'Correctivo'].map((t) {
                      return DropdownMenuItem(value: t, child: Text(t));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedType = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: ['Pendiente', 'En Proceso', 'Finalizado'].map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedStatus = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: costController,
                    decoration: const InputDecoration(labelText: 'Costo de Reparación (\$)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: timeController,
                    decoration: const InputDecoration(labelText: 'Tiempo de Ejecución (Horas)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Fecha Programada: ${selectedDate.toLocal().toString().split(' ')[0]}'),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        child: const Text('Seleccionar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: selectedAssetId == null || selectedProviderId == null || selectedSucursalId == null
                    ? null
                    : () async {
                        final confirm = await showConfirmationDialog(
                          context: context,
                          title: isEditing ? 'Confirmar Edición' : 'Confirmar Registro',
                          content: '¿Estás seguro de que deseas guardar esta orden de trabajo?',
                        );

                        if (confirm == true) {
                          final provider = providerState.proveedores.firstWhere((p) => p.id == selectedProviderId);
                          final asset = assetState.activos.firstWhere((a) => a.idActivo == selectedAssetId);

                          final newJob = Mantenimiento(
                            id: isEditing ? job.id : '',
                            idActivo: selectedAssetId!,
                            idProveedor: selectedProviderId!,
                            nombreProveedor: provider.nombre,
                            tipoMantenimiento: selectedType,
                            estado: selectedStatus,
                            tiempoEjecucion: double.tryParse(timeController.text) ?? 0.0,
                            costoReparacion: double.tryParse(costController.text) ?? 0.0,
                            fechaProgramada: selectedDate,
                            fechaCierre: isEditing ? job.fechaCierre : null,
                            idEmpresa: asset.idEmpresa,
                            idSucursal: selectedSucursalId!,
                          );

                          if (isEditing) {
                            await ref.read(mantenimientoViewModelProvider.notifier).editMantenimiento(newJob);
                          } else {
                            await ref.read(mantenimientoViewModelProvider.notifier).addMantenimiento(newJob);
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        }
                      },
                child: const Text('Guardar'),
              ),
            ],
          );
        }
      ),
    );
  }
}
