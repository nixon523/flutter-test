import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/tipo_activo_viewmodel.dart';
import '../../../empresas/presentation/viewmodels/empresa_sucursal_viewmodel.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class TipoActivoListPage extends ConsumerWidget {
  const TipoActivoListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tipoActivoViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    
    final currentUser = ref.watch(currentUserProvider);
    final canCreate = currentUser?.hasPermission('CREAR_TIPOS_ACTIVOS') ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de Activo'),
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
                label: const Text('Nuevo Tipo'),
                onPressed: () => _showCreateDialog(context, ref),
              ),
            ),
        ],
      ),
      body: state.isLoading && state.tiposActivos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.errorMessage != null
              ? Center(child: Text('Error: ${state.errorMessage}', style: const TextStyle(color: Colors.red)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.tiposActivos.length,
                  itemBuilder: (context, index) {
                    final item = state.tiposActivos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(Icons.category_outlined,
                            color: Theme.of(context).colorScheme.primary),
                        title: Text(item.nombreTipoActivo, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(item.descripcion),
                      ),
                    );
                  },
                ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final empresaSucursalState = ref.read(empresaSucursalViewModelProvider);

    String? selectedEmpresaId = empresaSucursalState.empresas.isNotEmpty ? empresaSucursalState.empresas.first.id : null;
    List<String> selectedSucursales = [];

    if (empresaSucursalState.empresas.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Aviso'),
          content: const Text('Debe registrar al menos una empresa antes de crear tipos de activos.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }

    // Set initial branch list for first company
    if (selectedEmpresaId != null) {
      ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(selectedEmpresaId);
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final currentBranches = ref.watch(empresaSucursalViewModelProvider).sucursalesDeEmpresaSeleccionada;

          return AlertDialog(
            title: const Text('Nuevo Tipo de Activo'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nombre del Tipo'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedEmpresaId,
                    decoration: const InputDecoration(labelText: 'Empresa'),
                    items: empresaSucursalState.empresas.map((e) {
                      return DropdownMenuItem(value: e.id, child: Text(e.nombre));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedEmpresaId = val;
                          selectedSucursales.clear();
                        });
                        ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Sucursales Autorizadas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: selectedEmpresaId == null || selectedSucursales.isEmpty
                    ? null
                    : () async {
                        if (nameController.text.isNotEmpty) {
                          final confirm = await showConfirmationDialog(
                            context: context,
                            title: 'Confirmar Creación',
                            content: '¿Estás seguro de que deseas crear este tipo de activo?',
                          );

                          if (confirm == true) {
                            ref.read(tipoActivoViewModelProvider.notifier).addTipoActivo(
                              nameController.text.trim(),
                              descController.text.trim(),
                              selectedEmpresaId!,
                              selectedSucursales,
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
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
