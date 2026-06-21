import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/activo_viewmodel.dart';
import '../../domain/entities/activo.dart';
import '../../../empresas/presentation/viewmodels/empresa_sucursal_viewmodel.dart';
import '../../../tipo_activo/presentation/viewmodels/tipo_activo_viewmodel.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class ActivoListPage extends ConsumerWidget {
  const ActivoListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activoViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    
    final currentUser = ref.watch(currentUserProvider);
    final canCreate = currentUser?.hasPermission('CREAR_ACTIVOS') ?? false;
    final canEdit = currentUser?.hasPermission('EDITAR_ACTIVOS') ?? false;
    final canDelete = currentUser?.hasPermission('ELIMINAR_ACTIVOS') ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Activos'),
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
          if (canCreate)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Nuevo Activo'),
                onPressed: () => _showActivoFormDialog(context, ref),
              ),
            ),
        ],
      ),
      body: state.isLoading && state.activos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.errorMessage != null
              ? Center(child: Text('Error: ${state.errorMessage}', style: const TextStyle(color: Colors.red)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.activos.length,
                  itemBuilder: (context, index) {
                    final activo = state.activos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        title: Text(activo.nombreDelActivo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text('Modelo: ${activo.modelo} | Marca: ${activo.marca}'),
                            Text('Descripción: ${activo.descripcion}'),
                            const SizedBox(height: 12),
                            _buildStatusChip(activo.idEstadoActivo),
                          ],
                        ),
                        trailing: (canEdit || canDelete)
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (canEdit)
                                    IconButton(
                                      icon: Icon(Icons.edit_outlined,
                                          size: 18,
                                          color: Theme.of(context).colorScheme.primary),
                                      onPressed: () => _showActivoFormDialog(context, ref, activo: activo),
                                      tooltip: 'Editar activo',
                                    ),
                                  if (canDelete)
                                    IconButton(
                                      icon: Icon(Icons.delete_outline,
                                          size: 18,
                                          color: Theme.of(context).colorScheme.error),
                                      onPressed: () => _confirmDelete(context, ref, activo.idActivo),
                                      tooltip: 'Eliminar activo',
                                    ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    switch (status) {
      case 'HABILITADO':
        chipColor = Colors.green.shade600;
        break;
      case 'MANTENIMIENTO':
        chipColor = Colors.orange.shade600;
        break;
      case 'DAÑADO':
        chipColor = Colors.red.shade600;
        break;
      case 'NO DISPONIBLE':
        chipColor = Colors.blue.shade600;
        break;
      default:
        chipColor = Colors.grey.shade600;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Activo'),
        content: const Text('¿Estás seguro de que deseas eliminar este activo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(activoViewModelProvider.notifier).removeActivo(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showActivoFormDialog(BuildContext context, WidgetRef ref, {Activo? activo}) {
    final isEditing = activo != null;
    final empresaSucursalState = ref.watch(empresaSucursalViewModelProvider);
    final tipoActivoState = ref.watch(tipoActivoViewModelProvider);

    final nameController = TextEditingController(text: activo?.nombreDelActivo ?? '');
    final modelController = TextEditingController(text: activo?.modelo ?? '');
    final brandController = TextEditingController(text: activo?.marca ?? '');
    final descController = TextEditingController(text: activo?.descripcion ?? '');

    String? selectedEmpresaId = isEditing ? activo.idEmpresa : (empresaSucursalState.empresas.isNotEmpty ? empresaSucursalState.empresas.first.id : null);
    List<String> selectedSucursales = isEditing ? List.from(activo.idSucursal) : [];
    String? selectedTipoActivoId = isEditing ? activo.idTipoActivo : (tipoActivoState.tiposActivos.isNotEmpty ? tipoActivoState.tiposActivos.first.idTipoActivo : null);
    String selectedEstado = isEditing ? activo.idEstadoActivo : 'HABILITADO';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // If company changes, load branches
          final currentBranches = empresaSucursalState.sucursalesDeEmpresaSeleccionada;

          return AlertDialog(
            title: Text(isEditing ? 'Editar Activo' : 'Nuevo Activo'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nombre del Activo')),
                  const SizedBox(height: 12),
                  if (empresaSucursalState.empresas.isEmpty)
                    const Text('Crea una empresa primero.', style: TextStyle(color: Colors.red))
                  else
                    DropdownButtonFormField<String>(
                      value: selectedEmpresaId,
                      decoration: const InputDecoration(labelText: 'Empresa'),
                      items: empresaSucursalState.empresas.map((e) => DropdownMenuItem(value: e.id, child: Text(e.nombre))).toList(),
                      onChanged: isEditing ? null : (val) {
                        if (val != null) {
                          setState(() {
                            selectedEmpresaId = val;
                            selectedSucursales.clear();
                          });
                          ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(val);
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Sucursales (Selección Múltiple):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: currentBranches.map((branch) {
                      final isSelected = selectedSucursales.contains(branch.id);
                      return FilterChip(
                        label: Text(branch.nombre),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              selectedSucursales.add(branch.id);
                            } else {
                              selectedSucursales.remove(branch.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  if (tipoActivoState.tiposActivos.isEmpty)
                    const Text('Crea un tipo de activo primero.', style: TextStyle(color: Colors.red))
                  else
                    DropdownButtonFormField<String>(
                      value: selectedTipoActivoId,
                      decoration: const InputDecoration(labelText: 'Tipo de Activo'),
                      items: tipoActivoState.tiposActivos.map((t) => DropdownMenuItem(value: t.idTipoActivo, child: Text(t.nombreTipoActivo))).toList(),
                      onChanged: (val) => setState(() => selectedTipoActivoId = val),
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedEstado,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: ['HABILITADO', 'INABILITADO', 'MANTENIMIENTO', 'DAÑADO', 'NO DISPONIBLE'].map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (val) => setState(() => selectedEstado = val!),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: modelController, decoration: const InputDecoration(labelText: 'Modelo')),
                  TextField(controller: brandController, decoration: const InputDecoration(labelText: 'Marca')),
                  TextField(controller: descController, decoration: const InputDecoration(labelText: 'Descripción')),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: selectedEmpresaId == null || selectedTipoActivoId == null || selectedSucursales.isEmpty
                    ? null
                    : () async {
                        final confirm = await showConfirmationDialog(
                          context: context,
                          title: isEditing ? 'Confirmar Edición' : 'Confirmar Registro',
                          content: '¿Estás seguro de que deseas guardar este activo?',
                        );

                        if (confirm == true) {
                          final newActivo = Activo(
                            idActivo: isEditing ? activo.idActivo : '',
                            idEmpresa: selectedEmpresaId!,
                            idSucursal: selectedSucursales,
                            nombreDelActivo: nameController.text.trim(),
                            idTipoActivo: selectedTipoActivoId!,
                            modelo: modelController.text.trim(),
                            marca: brandController.text.trim(),
                            descripcion: descController.text.trim(),
                            idEstadoActivo: selectedEstado,
                          );

                          if (isEditing) {
                            await ref.read(activoViewModelProvider.notifier).editActivo(newActivo);
                          } else {
                            await ref.read(activoViewModelProvider.notifier).addActivo(newActivo);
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
