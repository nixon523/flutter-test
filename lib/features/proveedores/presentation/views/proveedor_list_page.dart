import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/proveedor.dart';
import '../viewmodels/proveedor_viewmodel.dart';
import '../../../empresas/presentation/viewmodels/empresa_sucursal_viewmodel.dart';
import '../../../tipo_proveedor/presentation/viewmodels/tipo_proveedor_viewmodel.dart';
import '../../../tipo_proveedor/domain/entities/tipo_proveedor.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class ProviderListPage extends ConsumerWidget {
  const ProviderListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(proveedorViewModelProvider);
    final viewModel = ref.read(proveedorViewModelProvider.notifier);
    final tiposState = ref.watch(tipoProveedorViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final currentUser = ref.watch(currentUserProvider);
    final canCreate = currentUser?.hasPermission('CREAR_PROVEEDORES') ?? false;
    final canEdit = currentUser?.hasPermission('EDITAR_PROVEEDORES') ?? false;
    final canDelete = currentUser?.hasPermission('ELIMINAR_PROVEEDORES') ?? false;

    // Helper: resolve TipoProveedor name from ID
    String tipoNombre(String idTipo) {
      try {
        return tiposState.tiposProveedor
            .firstWhere((t) => t.idTipoProveedor == idTipo)
            .nombreTipoProveedor;
      } catch (_) {
        return idTipo.isNotEmpty ? idTipo : '—';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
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
                label: const Text('Nuevo Proveedor'),
                onPressed: () => _showAddProviderDialog(
                    context, ref, viewModel, tiposState.tiposProveedor),
              ),
            ),
        ],
      ),
      body: state.isLoading && state.proveedores.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.errorMessage != null
              ? Center(child: Text('Error: ${state.errorMessage}'))
              : state.proveedores.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.handyman_outlined,
                              size: 64,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No hay proveedores registrados',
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
                      itemCount: state.proveedores.length,
                      itemBuilder: (context, index) {
                        final provider = state.proveedores[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: Icon(
                              Icons.handyman_outlined,
                              size: 20,
                              color: colorScheme.onSurface.withAlpha(140),
                            ),
                            title: Text(provider.nombre,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '${tipoNombre(provider.idTipoProveedor)}\n${provider.contacto}',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (canEdit)
                                  IconButton(
                                    icon: Icon(Icons.edit_outlined,
                                        size: 18,
                                        color: colorScheme.primary),
                                    onPressed: () =>
                                        _showEditProviderDialog(
                                            context,
                                            ref,
                                            viewModel,
                                            provider,
                                            tiposState.tiposProveedor),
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
                                        title: 'Eliminar Proveedor',
                                        content:
                                            '¿Estás seguro de que deseas eliminar a "${provider.nombre}"?',
                                      );
                                      if (confirm == true) {
                                        viewModel
                                            .removeProveedor(provider.id);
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

  void _showAddProviderDialog(
    BuildContext context,
    WidgetRef ref,
    ProveedorViewModel viewModel,
    List<TipoProveedor> tiposProveedor,
  ) {
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final empresaSucursalState = ref.read(empresaSucursalViewModelProvider);

    String? selectedEmpresaId = empresaSucursalState.empresas.isNotEmpty
        ? empresaSucursalState.empresas.first.id
        : null;
    List<String> selectedSucursales = [];
    String? selectedTipoProveedorId =
        tiposProveedor.isNotEmpty ? tiposProveedor.first.idTipoProveedor : null;

    if (empresaSucursalState.empresas.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Aviso'),
          content: const Text(
              'Debe registrar al menos una empresa antes de crear proveedores.'),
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

    if (selectedEmpresaId != null) {
      ref
          .read(empresaSucursalViewModelProvider.notifier)
          .selectEmpresa(selectedEmpresaId);
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final currentBranches = ref
              .watch(empresaSucursalViewModelProvider)
              .sucursalesDeEmpresaSeleccionada;

          return AlertDialog(
            title: const Text('Registrar Proveedor'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Nombre o Empresa',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contactCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Contacto (Tel/Email)',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  // Combo box para Tipo de Proveedor
                  DropdownButtonFormField<String>(
                    value: selectedTipoProveedorId,
                    decoration: const InputDecoration(
                        labelText: 'Tipo de Proveedor',
                        border: OutlineInputBorder()),
                    items: tiposProveedor.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo.idTipoProveedor,
                        child: Text(tipo.nombreTipoProveedor),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => selectedTipoProveedorId = val);
                    },
                    hint: tiposProveedor.isEmpty
                        ? const Text('Sin tipos registrados')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedEmpresaId,
                    decoration: const InputDecoration(
                        labelText: 'Empresa',
                        border: OutlineInputBorder()),
                    items: empresaSucursalState.empresas.map((e) {
                      return DropdownMenuItem(
                          value: e.id, child: Text(e.nombre));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedEmpresaId = val;
                          selectedSucursales.clear();
                        });
                        ref
                            .read(empresaSucursalViewModelProvider.notifier)
                            .selectEmpresa(val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Sucursales Autorizadas:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: currentBranches.map((branch) {
                      final isSelected =
                          selectedSucursales.contains(branch.id);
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
                onPressed: selectedEmpresaId == null ||
                        selectedSucursales.isEmpty ||
                        selectedTipoProveedorId == null
                    ? null
                    : () async {
                        if (nameCtrl.text.isNotEmpty) {
                          final confirm = await showConfirmationDialog(
                            context: context,
                            title: 'Confirmar Creación',
                            content:
                                '¿Estás seguro de que deseas registrar este proveedor?',
                          );
                          if (confirm == true) {
                            viewModel.addProveedor(Proveedor(
                              id: '',
                              nombre: nameCtrl.text.trim(),
                              contacto: contactCtrl.text.trim(),
                              idTipoProveedor: selectedTipoProveedorId!,
                              idEmpresa: selectedEmpresaId!,
                              idSucursal: selectedSucursales,
                            ));
                            if (context.mounted) Navigator.pop(context);
                          }
                        }
                      },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditProviderDialog(
    BuildContext context,
    WidgetRef ref,
    ProveedorViewModel viewModel,
    Proveedor provider,
    List<TipoProveedor> tiposProveedor,
  ) {
    final nameCtrl = TextEditingController(text: provider.nombre);
    final contactCtrl = TextEditingController(text: provider.contacto);
    final empresaSucursalState = ref.read(empresaSucursalViewModelProvider);

    String? selectedEmpresaId = provider.idEmpresa.isNotEmpty
        ? provider.idEmpresa
        : (empresaSucursalState.empresas.isNotEmpty
            ? empresaSucursalState.empresas.first.id
            : null);
    List<String> selectedSucursales = List.from(provider.idSucursal);
    String? selectedTipoProveedorId = provider.idTipoProveedor.isNotEmpty
        ? provider.idTipoProveedor
        : (tiposProveedor.isNotEmpty
            ? tiposProveedor.first.idTipoProveedor
            : null);

    if (selectedEmpresaId != null) {
      ref
          .read(empresaSucursalViewModelProvider.notifier)
          .selectEmpresa(selectedEmpresaId);
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final currentBranches = ref
              .watch(empresaSucursalViewModelProvider)
              .sucursalesDeEmpresaSeleccionada;

          return AlertDialog(
            title: const Text('Editar Proveedor'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Nombre o Empresa',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contactCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Contacto (Tel/Email)',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedTipoProveedorId,
                    decoration: const InputDecoration(
                        labelText: 'Tipo de Proveedor',
                        border: OutlineInputBorder()),
                    items: tiposProveedor.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo.idTipoProveedor,
                        child: Text(tipo.nombreTipoProveedor),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => selectedTipoProveedorId = val);
                    },
                    hint: tiposProveedor.isEmpty
                        ? const Text('Sin tipos registrados')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedEmpresaId,
                    decoration: const InputDecoration(
                        labelText: 'Empresa',
                        border: OutlineInputBorder()),
                    items: empresaSucursalState.empresas.map((e) {
                      return DropdownMenuItem(
                          value: e.id, child: Text(e.nombre));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedEmpresaId = val;
                          selectedSucursales.clear();
                        });
                        ref
                            .read(empresaSucursalViewModelProvider.notifier)
                            .selectEmpresa(val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Sucursales Autorizadas:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: currentBranches.map((branch) {
                      final isSelected =
                          selectedSucursales.contains(branch.id);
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
                onPressed: selectedEmpresaId == null ||
                        selectedSucursales.isEmpty ||
                        selectedTipoProveedorId == null
                    ? null
                    : () async {
                        if (nameCtrl.text.isNotEmpty) {
                          final confirm = await showConfirmationDialog(
                            context: context,
                            title: 'Confirmar Edición',
                            content:
                                '¿Deseas guardar los cambios en "${nameCtrl.text.trim()}"?',
                          );
                          if (confirm == true) {
                            viewModel.editProveedor(provider.copyWith(
                              nombre: nameCtrl.text.trim(),
                              contacto: contactCtrl.text.trim(),
                              idTipoProveedor: selectedTipoProveedorId,
                              idEmpresa: selectedEmpresaId,
                              idSucursal: selectedSucursales,
                            ));
                            if (context.mounted) Navigator.pop(context);
                          }
                        }
                      },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }
}
