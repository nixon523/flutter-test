import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/tipo_proveedor_viewmodel.dart';
import '../../domain/entities/tipo_proveedor.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class TipoProveedorListPage extends ConsumerWidget {
  const TipoProveedorListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tipoProveedorViewModelProvider);
    final viewModel = ref.read(tipoProveedorViewModelProvider.notifier);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final currentUser = ref.watch(currentUserProvider);
    final canCreate = currentUser?.hasPermission('CREAR_TIPOS_PROVEEDORES') ?? false;
    final canEdit = currentUser?.hasPermission('EDITAR_TIPOS_PROVEEDORES') ?? false;
    final canDelete = currentUser?.hasPermission('ELIMINAR_TIPOS_PROVEEDORES') ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de Proveedor'),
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
          if (canCreate)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Nuevo Tipo'),
                onPressed: () => _showCreateDialog(context, ref, viewModel),
              ),
            ),
        ],
      ),
      body: state.isLoading && state.tiposProveedor.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.errorMessage != null
              ? Center(child: Text('Error: ${state.errorMessage}'))
              : state.tiposProveedor.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.category_outlined,
                              size: 64,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No hay tipos de proveedor registrados',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.tiposProveedor.length,
                      itemBuilder: (context, index) {
                        final tipo = state.tiposProveedor[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                             leading: Icon(
                              Icons.business_center_outlined,
                              size: 20,
                              color: colorScheme.onSurface.withAlpha(140),
                            ),
                            title: Text(tipo.nombreTipoProveedor,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (canEdit)
                                  IconButton(
                                    icon: Icon(Icons.edit_outlined,
                                        size: 18,
                                        color: colorScheme.primary),
                                    onPressed: () => _showEditDialog(
                                        context, ref, viewModel, tipo),
                                  ),
                                if (canDelete)
                                  IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        size: 18,
                                        color: colorScheme.error),
                                    onPressed: () async {
                                      final confirm =
                                          await showConfirmationDialog(
                                        context: context,
                                        title: 'Eliminar Tipo de Proveedor',
                                        content:
                                            '¿Estás seguro de que deseas eliminar "${tipo.nombreTipoProveedor}"?',
                                      );
                                      if (confirm == true) {
                                        viewModel.removeTipoProveedor(
                                            tipo.idTipoProveedor);
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }


  void _showCreateDialog(BuildContext context, WidgetRef ref,
      TipoProveedorViewModel viewModel) {
    final nombreCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo Tipo de Proveedor'),
        content: TextField(
          controller: nombreCtrl,
          decoration: const InputDecoration(
            labelText: 'Nombre del Tipo de Proveedor',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreCtrl.text.trim().isNotEmpty) {
                final confirm = await showConfirmationDialog(
                  context: context,
                  title: 'Confirmar Creación',
                  content:
                      '¿Deseas crear el tipo de proveedor "${nombreCtrl.text.trim()}"?',
                );
                if (confirm == true) {
                  viewModel.addTipoProveedor(TipoProveedor(
                    idTipoProveedor: '',
                    nombreTipoProveedor: nombreCtrl.text.trim(),
                  ));
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref,
      TipoProveedorViewModel viewModel, TipoProveedor tipo) {
    final nombreCtrl =
        TextEditingController(text: tipo.nombreTipoProveedor);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Tipo de Proveedor'),
        content: TextField(
          controller: nombreCtrl,
          decoration: const InputDecoration(
            labelText: 'Nombre del Tipo de Proveedor',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreCtrl.text.trim().isNotEmpty) {
                final confirm = await showConfirmationDialog(
                  context: context,
                  title: 'Confirmar Edición',
                  content:
                      '¿Deseas guardar los cambios en "${nombreCtrl.text.trim()}"?',
                );
                if (confirm == true) {
                  viewModel.editTipoProveedor(tipo.copyWith(
                    nombreTipoProveedor: nombreCtrl.text.trim(),
                  ));
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
