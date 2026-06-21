import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../empresas/domain/entities/empresa.dart';
import '../../../empresas/presentation/viewmodels/empresa_sucursal_viewmodel.dart';
import '../../../usuarios/presentation/viewmodels/usuario_viewmodel.dart';
import '../../../usuarios/domain/entities/usuario.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../sucursales/domain/entities/sucursal.dart';
import '../../../sucursales/presentation/providers/sucursal_providers.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class ConfiguracionPage extends ConsumerWidget {
  const ConfiguracionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final empresaSucursalState = ref.watch(empresaSucursalViewModelProvider);
    final usuarioState = ref.watch(usuarioViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    
    final currentUser = ref.watch(currentUserProvider);
    final canCreateEmpresa = currentUser?.hasPermission('CREAR_EMPRESAS') ?? false;
    final canCreateSucursal = currentUser?.hasPermission('CREAR_SUCURSALES') ?? false;
    final canCreateUsuario = currentUser?.hasPermission('CREAR_USUARIOS') ?? false;

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth <= 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del Sistema'),
        leading: isMobile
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
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Panel de Administración',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Gestiona las empresas, sucursales y cuentas de usuarios con sus respectivos accesos.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),

            // Admin Module Cards
            Column(
              children: [
                _buildAdminCard(
                  context: context,
                  isDark: isDark,
                  title: 'Empresas',
                  subtitle: '${empresaSucursalState.empresas.length} registradas',
                  icon: Icons.business_outlined,
                  buttonText: 'Nueva Empresa',
                  onPressed: canCreateEmpresa ? () => _showCrearEmpresaDialog(context, ref) : null,
                ),
                const SizedBox(height: 8),
                _buildAdminCard(
                  context: context,
                  isDark: isDark,
                  title: 'Sucursales',
                  subtitle: 'Gestionar por empresa',
                  icon: Icons.store_outlined,
                  buttonText: 'Nueva Sucursal',
                  onPressed: canCreateSucursal ? () => _showCrearSucursalDialog(context, ref, empresaSucursalState) : null,
                ),
                const SizedBox(height: 8),
                _buildAdminCard(
                  context: context,
                  isDark: isDark,
                  title: 'Usuarios',
                  subtitle: '${usuarioState.usuarios.length} activos',
                  icon: Icons.people_outline,
                  buttonText: 'Nuevo Usuario',
                  onPressed: canCreateUsuario ? () => _showCrearUsuarioDialog(context, ref, empresaSucursalState) : null,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Resumen de Registros',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildSummaryLists(context, ref, empresaSucursalState, usuarioState, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard({
    required BuildContext context,
    required bool isDark,
    required String title,
    required String subtitle,
    required IconData icon,
    required String buttonText,
    required VoidCallback? onPressed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.primary.withAlpha(16),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 18, color: colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          if (onPressed != null)
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.add, size: 14),
              label: Text(buttonText),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary.withAlpha(120)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            )
          else
            Tooltip(
              message: 'Sin permiso',
              child: OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.add, size: 14),
                label: Text(buttonText),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryLists(
    BuildContext context,
    WidgetRef ref,
    EmpresaSucursalState empresaSucursalState,
    UsuarioState usuarioState,
    bool isDark,
  ) {
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'Empresas'),
              Tab(text: 'Sucursales'),
              Tab(text: 'Usuarios'),
            ],
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: isDark ? Colors.white54 : Colors.black45,
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 350,
            child: TabBarView(
              children: [
                // Empresas tab list
                empresaSucursalState.empresas.isEmpty
                    ? const Center(child: Text('No hay empresas registradas'))
                    : ListView.builder(
                        itemCount: empresaSucursalState.empresas.length,
                        itemBuilder: (context, index) {
                          final e = empresaSucursalState.empresas[index];
                          final currentUser = ref.watch(currentUserProvider);
                          final canEdit = currentUser?.hasPermission('EDITAR_EMPRESAS') ?? false;
                          final canDelete = currentUser?.hasPermission('ELIMINAR_EMPRESAS') ?? false;
                          return Card(
                            child: ListTile(
                              leading: Icon(Icons.business_outlined,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary),
                              title: Text(e.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('ID: ${e.id}'),
                              trailing: (canEdit || canDelete)
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (canEdit)
                                          IconButton(
                                            icon: Icon(Icons.edit_outlined,
                                                size: 18,
                                                color: Theme.of(context).colorScheme.primary),
                                            onPressed: () => _showEditarEmpresaDialog(context, ref, e),
                                          ),
                                        if (canDelete)
                                          IconButton(
                                            icon: Icon(Icons.delete_outline,
                                                size: 18,
                                                color: Theme.of(context).colorScheme.error),
                                            onPressed: () => _handleDeleteEmpresa(context, ref, e),
                                          ),
                                      ],
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                // Sucursales tab list
                empresaSucursalState.empresas.isEmpty
                    ? const Center(child: Text('Selecciona una empresa para cargar sus sucursales'))
                    : Column(
                        children: [
                          DropdownButtonFormField<String>(
                            value: empresaSucursalState.idEmpresaSeleccionada,
                            decoration: const InputDecoration(labelText: 'Filtrar por Empresa'),
                            items: empresaSucursalState.empresas.map((e) {
                              return DropdownMenuItem(value: e.id, child: Text(e.nombre));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                ref.read(empresaSucursalViewModelProvider.notifier).selectEmpresa(val);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: empresaSucursalState.sucursalesDeEmpresaSeleccionada.isEmpty
                                ? const Center(child: Text('No hay sucursales para esta empresa'))
                                : ListView.builder(
                                    itemCount: empresaSucursalState.sucursalesDeEmpresaSeleccionada.length,
                                    itemBuilder: (context, index) {
                                      final s = empresaSucursalState.sucursalesDeEmpresaSeleccionada[index];
                                      final currentUser = ref.watch(currentUserProvider);
                                      final canEdit = currentUser?.hasPermission('EDITAR_SUCURSALES') ?? false;
                                      final canDelete = currentUser?.hasPermission('ELIMINAR_SUCURSALES') ?? false;
                                      return Card(
                                        child: ListTile(
                                          leading: Icon(Icons.store_outlined,
                                              size: 18,
                                              color: Theme.of(context).colorScheme.primary),
                                          title: Text(s.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text('ID: ${s.id}'),
                                          trailing: (canEdit || canDelete)
                                              ? Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    if (canEdit)
                                                      IconButton(
                                                        icon: Icon(Icons.edit_outlined,
                                                            size: 18,
                                                            color: Theme.of(context).colorScheme.primary),
                                                        onPressed: () => _showEditarSucursalDialog(context, ref, s),
                                                      ),
                                                    if (canDelete)
                                                      IconButton(
                                                        icon: Icon(Icons.delete_outline,
                                                            size: 18,
                                                            color: Theme.of(context).colorScheme.error),
                                                        onPressed: () => _handleDeleteSucursal(context, ref, s),
                                                      ),
                                                  ],
                                                )
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                // Usuarios tab list
                usuarioState.usuarios.isEmpty
                    ? const Center(child: Text('No hay usuarios registrados'))
                    : ListView.builder(
                        itemCount: usuarioState.usuarios.length,
                        itemBuilder: (context, index) {
                          final u = usuarioState.usuarios[index];
                          final currentUser = ref.watch(currentUserProvider);
                          final canCrearUsuario = currentUser?.hasPermission('CREAR_USUARIOS') ?? false;
                          final canEliminarUsuario = currentUser?.hasPermission('ELIMINAR_USUARIOS') ?? false;
                          
                          return Card(
                            child: ListTile(
                              leading: Icon(Icons.person_outline,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.onSurface.withAlpha(160)),
                              title: Text(u.usuario, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Empresas: ${u.idEmpresa.length} | Sucursales: ${u.idSucursal.length}'),
                              trailing: (canCrearUsuario || canEliminarUsuario)
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (canCrearUsuario)
                                          IconButton(
                                            icon: Icon(Icons.edit_outlined,
                                                size: 18,
                                                color: Theme.of(context).colorScheme.primary),
                                            onPressed: () {
                                              _showEditarUsuarioDialog(context, ref, empresaSucursalState, u);
                                            },
                                          ),
                                        if (canEliminarUsuario)
                                          IconButton(
                                            icon: Icon(Icons.delete_outline,
                                                size: 18,
                                                color: Theme.of(context).colorScheme.error),
                                            onPressed: () {
                                              ref.read(usuarioViewModelProvider.notifier).removeUsuario(u.idUsuario);
                                            },
                                          ),
                                      ],
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showCrearEmpresaDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Nueva Empresa'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nombre de la Empresa'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nameController.text.trim();
              if (nombre.isNotEmpty) {
                await ref.read(empresaSucursalViewModelProvider.notifier).addEmpresa(nombre);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showCrearSucursalDialog(
    BuildContext context,
    WidgetRef ref,
    EmpresaSucursalState state,
  ) {
    final nameController = TextEditingController();
    String? selectedEmpresaId = state.idEmpresaSeleccionada ?? (state.empresas.isNotEmpty ? state.empresas.first.id : null);

    if (state.empresas.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Aviso'),
          content: const Text('Debe crear al menos una empresa antes de registrar sucursales.'),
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

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Crear Nueva Sucursal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedEmpresaId,
                decoration: const InputDecoration(labelText: 'Empresa Relacionada'),
                items: state.empresas.map((e) {
                  return DropdownMenuItem(value: e.id, child: Text(e.nombre));
                }).toList(),
                onChanged: (val) {
                  setState(() => selectedEmpresaId = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre de la Sucursal'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nombre = nameController.text.trim();
                if (nombre.isNotEmpty && selectedEmpresaId != null) {
                  await ref.read(empresaSucursalViewModelProvider.notifier).addSucursal(nombre, selectedEmpresaId!);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditarEmpresaDialog(BuildContext context, WidgetRef ref, Empresa empresa) {
    final nameController = TextEditingController(text: empresa.nombre);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Empresa'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nombre de la Empresa'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nameController.text.trim();
              if (nombre.isNotEmpty) {
                await ref.read(empresaSucursalViewModelProvider.notifier).updateEmpresa(empresa.id, nombre);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteEmpresa(BuildContext context, WidgetRef ref, Empresa empresa) async {
    final confirm = await showConfirmationDialog(
      context: context,
      title: 'Eliminar Empresa',
      content: '¿Estás seguro de eliminar la empresa "${empresa.nombre}"?\nEsta acción no se puede deshacer.',
    );
    if (confirm == true) {
      await ref.read(empresaSucursalViewModelProvider.notifier).deleteEmpresa(empresa.id);
    }
  }

  void _showEditarSucursalDialog(BuildContext context, WidgetRef ref, Sucursal sucursal) {
    final nameController = TextEditingController(text: sucursal.nombre);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Sucursal'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nombre de la Sucursal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nameController.text.trim();
              if (nombre.isNotEmpty) {
                await ref.read(empresaSucursalViewModelProvider.notifier).updateSucursal(sucursal.id, nombre, sucursal.idEmpresa);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteSucursal(BuildContext context, WidgetRef ref, Sucursal sucursal) async {
    final confirm = await showConfirmationDialog(
      context: context,
      title: 'Eliminar Sucursal',
      content: '¿Estás seguro de eliminar la sucursal "${sucursal.nombre}"?\nEsta acción no se puede deshacer.',
    );
    if (confirm == true) {
      await ref.read(empresaSucursalViewModelProvider.notifier).deleteSucursal(sucursal.id, sucursal.idEmpresa);
    }
  }

  void _showCrearUsuarioDialog(
    BuildContext context,
    WidgetRef ref,
    EmpresaSucursalState state,
  ) {
    final userController = TextEditingController();
    final passController = TextEditingController();

    List<String> selectedEmpresas = [];
    List<String> selectedSucursales = [];
    List<String> selectedPermisos = ['LEER_ACTIVOS'];



    if (state.empresas.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Aviso'),
          content: const Text('Debe registrar empresas y sucursales antes de crear usuarios.'),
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

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Local helper to load sucursales of selected empresas
          return AlertDialog(
            title: const Text('Crear Nuevo Usuario'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: userController,
                    decoration: const InputDecoration(labelText: 'Usuario / Login'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passController,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),
                  const Text('Empresas Autorizadas:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: state.empresas.map((emp) {
                      final isSelected = selectedEmpresas.contains(emp.id);
                      return FilterChip(
                        label: Text(emp.nombre),
                        selected: isSelected,
                        onSelected: (val) async {
                          setState(() {
                            if (val) {
                              selectedEmpresas.add(emp.id);
                            } else {
                              selectedEmpresas.remove(emp.id);
                              // Clean orphaned branch selections
                              selectedSucursales.clear();
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  if (selectedEmpresas.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Cargar Sucursales de Empresas Seleccionadas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    // We asynchronously retrieve sucursales using UseCase
                    FutureBuilder<List<Sucursal>>(
                      future: _getMergedBranches(ref, selectedEmpresas),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)));
                        }
                        final list = snapshot.data ?? [];
                        if (list.isEmpty) {
                          return const Text('No hay sucursales registradas para estas empresas.');
                        }
                        return Wrap(
                          spacing: 8,
                          children: list.map((suc) {
                            final isSelected = selectedSucursales.contains(suc.id);
                            return FilterChip(
                              label: Text(suc.nombre),
                              selected: isSelected,
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    selectedSucursales.add(suc.id);
                                  } else {
                                    selectedSucursales.remove(suc.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                  _buildGroupedPermissions(setState, selectedPermisos),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: selectedEmpresas.isEmpty || userController.text.trim().isEmpty
                    ? null
                    : () async {
                        final confirm = await showConfirmationDialog(
                          context: context,
                          title: 'Confirmar registro de usuario',
                          content: '¿Estás seguro de registrar este usuario en el sistema?',
                        );
                        if (confirm == true) {
                          final newUser = Usuario(
                            idUsuario: '',
                            usuario: userController.text.trim(),
                            contrasena: passController.text,
                            idEmpresa: selectedEmpresas,
                            idSucursal: selectedSucursales,
                            permisos: selectedPermisos,
                          );

                          await ref.read(usuarioViewModelProvider.notifier).addUsuario(newUser);
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                child: const Text('Crear Usuario'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGroupedPermissions(StateSetter dialogSetState, List<String> selectedPermisos) {
    Widget permissionTile(String val, String desc, {double leftPadding = 0}) {
      return Padding(
        padding: EdgeInsets.only(left: leftPadding),
        child: CheckboxListTile(
          title: Text(desc, style: TextStyle(fontSize: leftPadding > 0 ? 13 : 14)),
          value: selectedPermisos.contains(val),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add(val);
              } else {
                selectedPermisos.remove(val);
              }
            });
          },
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text('Permisos por Módulo:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        
        // 1. Dashboard
        permissionTile('VER_DASHBOARD', 'Ver Dashboard y Reportes'),
        const Divider(height: 8),

        // 2. Activos
        CheckboxListTile(
          title: const Text('Ver Activos (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_ACTIVOS'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_ACTIVOS');
              } else {
                selectedPermisos.remove('VER_ACTIVOS');
                selectedPermisos.remove('CREAR_ACTIVOS');
                selectedPermisos.remove('EDITAR_ACTIVOS');
                selectedPermisos.remove('ELIMINAR_ACTIVOS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_ACTIVOS')) ...[
          permissionTile('CREAR_ACTIVOS', 'Crear Activos', leftPadding: 24),
          permissionTile('EDITAR_ACTIVOS', 'Editar Activos', leftPadding: 24),
          permissionTile('ELIMINAR_ACTIVOS', 'Eliminar Activos', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 3. Tipos de Activos
        CheckboxListTile(
          title: const Text('Ver Tipos de Activos (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_TIPOS_ACTIVOS'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_TIPOS_ACTIVOS');
              } else {
                selectedPermisos.remove('VER_TIPOS_ACTIVOS');
                selectedPermisos.remove('CREAR_TIPOS_ACTIVOS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_TIPOS_ACTIVOS')) ...[
          permissionTile('CREAR_TIPOS_ACTIVOS', 'Crear Tipos de Activos', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 4. Proveedores
        CheckboxListTile(
          title: const Text('Ver Proveedores (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_PROVEEDORES'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_PROVEEDORES');
              } else {
                selectedPermisos.remove('VER_PROVEEDORES');
                selectedPermisos.remove('CREAR_PROVEEDORES');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_PROVEEDORES')) ...[
          permissionTile('CREAR_PROVEEDORES', 'Crear Proveedores', leftPadding: 24),
          permissionTile('EDITAR_PROVEEDORES', 'Editar Proveedores', leftPadding: 24),
          permissionTile('ELIMINAR_PROVEEDORES', 'Eliminar Proveedores', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 5. Tipos de Proveedor
        CheckboxListTile(
          title: const Text('Ver Tipos de Proveedor (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_TIPOS_PROVEEDORES'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_TIPOS_PROVEEDORES');
              } else {
                selectedPermisos.remove('VER_TIPOS_PROVEEDORES');
                selectedPermisos.remove('CREAR_TIPOS_PROVEEDORES');
                selectedPermisos.remove('EDITAR_TIPOS_PROVEEDORES');
                selectedPermisos.remove('ELIMINAR_TIPOS_PROVEEDORES');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_TIPOS_PROVEEDORES')) ...[
          permissionTile('CREAR_TIPOS_PROVEEDORES', 'Crear Tipos de Proveedor', leftPadding: 24),
          permissionTile('EDITAR_TIPOS_PROVEEDORES', 'Editar Tipos de Proveedor', leftPadding: 24),
          permissionTile('ELIMINAR_TIPOS_PROVEEDORES', 'Eliminar Tipos de Proveedor', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 5. Mantenimientos / OT
        CheckboxListTile(
          title: const Text('Ver Órdenes de Trabajo (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_MANTENIMIENTOS'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_MANTENIMIENTOS');
              } else {
                selectedPermisos.remove('VER_MANTENIMIENTOS');
                selectedPermisos.remove('CREAR_MANTENIMIENTOS');
                selectedPermisos.remove('EDITAR_MANTENIMIENTOS');
                selectedPermisos.remove('ELIMINAR_MANTENIMIENTOS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_MANTENIMIENTOS')) ...[
          permissionTile('CREAR_MANTENIMIENTOS', 'Crear Órdenes de Trabajo', leftPadding: 24),
          permissionTile('EDITAR_MANTENIMIENTOS', 'Editar Órdenes de Trabajo', leftPadding: 24),
          permissionTile('ELIMINAR_MANTENIMIENTOS', 'Eliminar Órdenes de Trabajo', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 6. Transferencias / Traslados
        CheckboxListTile(
          title: const Text('Ver Transferencias (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_TRANSFERENCIAS'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_TRANSFERENCIAS');
              } else {
                selectedPermisos.remove('VER_TRANSFERENCIAS');
                selectedPermisos.remove('CREAR_TRANSFERENCIAS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_TRANSFERENCIAS')) ...[
          permissionTile('CREAR_TRANSFERENCIAS', 'Crear Transferencias', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 8. Alertas
        CheckboxListTile(
          title: const Text('Ver Alertas (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_ALERTAS'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_ALERTAS');
              } else {
                selectedPermisos.remove('VER_ALERTAS');
                selectedPermisos.remove('EDITAR_ALERTAS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_ALERTAS')) ...[
          permissionTile('EDITAR_ALERTAS', 'Editar Alertas', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 9. Configuración
        CheckboxListTile(
          title: const Text('Ver Configuración (Habilitar Módulo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          value: selectedPermisos.contains('VER_CONFIGURACION'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) {
            dialogSetState(() {
              if (checked == true) {
                selectedPermisos.add('VER_CONFIGURACION');
              } else {
                selectedPermisos.remove('VER_CONFIGURACION');
                selectedPermisos.remove('CREAR_EMPRESAS');
                selectedPermisos.remove('CREAR_SUCURSALES');
                selectedPermisos.remove('CREAR_USUARIOS');
                selectedPermisos.remove('ELIMINAR_USUARIOS');
              }
            });
          },
        ),
        if (selectedPermisos.contains('VER_CONFIGURACION')) ...[
          permissionTile('CREAR_EMPRESAS', 'Crear Empresas', leftPadding: 24),
          permissionTile('EDITAR_EMPRESAS', 'Editar Empresas', leftPadding: 24),
          permissionTile('ELIMINAR_EMPRESAS', 'Eliminar Empresas', leftPadding: 24),
          permissionTile('CREAR_SUCURSALES', 'Crear Sucursales', leftPadding: 24),
          permissionTile('EDITAR_SUCURSALES', 'Editar Sucursales', leftPadding: 24),
          permissionTile('ELIMINAR_SUCURSALES', 'Eliminar Sucursales', leftPadding: 24),
          permissionTile('CREAR_USUARIOS', 'Crear Usuarios', leftPadding: 24),
          permissionTile('ELIMINAR_USUARIOS', 'Eliminar Usuarios', leftPadding: 24),
        ],
        const Divider(height: 8),

        // 7. Admin
        permissionTile('ADMIN', 'Acceso Administrador Completo (Super Admin)'),
      ],
    );
  }

  Future<List<Sucursal>> _getMergedBranches(WidgetRef ref, List<String> empresaIds) async {
    final useCase = ref.read(getSucursalesByEmpresaUseCaseProvider);
    List<Sucursal> merged = [];
    for (final id in empresaIds) {
      final res = await useCase(id);
      res.fold((_) {}, (list) => merged.addAll(list));
    }
    return merged;
  }

  void _showEditarUsuarioDialog(
    BuildContext context,
    WidgetRef ref,
    EmpresaSucursalState state,
    Usuario usuario,
  ) {
    final userController = TextEditingController(text: usuario.usuario);
    final passController = TextEditingController(text: usuario.contrasena);

    List<String> selectedEmpresas = List.from(usuario.idEmpresa);
    List<String> selectedSucursales = List.from(usuario.idSucursal);
    List<String> selectedPermisos = List.from(usuario.permisos);



    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Editar Usuario'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: userController,
                    decoration: const InputDecoration(labelText: 'Usuario / Login'),
                    enabled: false,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passController,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),
                  const Text('Empresas Autorizadas:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: state.empresas.map((emp) {
                      final isSelected = selectedEmpresas.contains(emp.id);
                      return FilterChip(
                        label: Text(emp.nombre),
                        selected: isSelected,
                        onSelected: (val) async {
                          setState(() {
                            if (val) {
                              selectedEmpresas.add(emp.id);
                            } else {
                              selectedEmpresas.remove(emp.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  if (selectedEmpresas.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Cargar Sucursales de Empresas Seleccionadas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Sucursal>>(
                      future: _getMergedBranches(ref, selectedEmpresas),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)));
                        }
                        final list = snapshot.data ?? [];
                        if (list.isEmpty) {
                          return const Text('No hay sucursales registradas para estas empresas.');
                        }
                        return Wrap(
                          spacing: 8,
                          children: list.map((suc) {
                            final isSelected = selectedSucursales.contains(suc.id);
                            return FilterChip(
                              label: Text(suc.nombre),
                              selected: isSelected,
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    selectedSucursales.add(suc.id);
                                  } else {
                                    selectedSucursales.remove(suc.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                  _buildGroupedPermissions(setState, selectedPermisos),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: selectedEmpresas.isEmpty || userController.text.trim().isEmpty
                    ? null
                    : () async {
                        final confirm = await showConfirmationDialog(
                          context: context,
                          title: 'Confirmar edición de usuario',
                          content: '¿Estás seguro de actualizar este usuario?',
                        );
                        if (confirm == true) {
                          final updatedUser = usuario.copyWith(
                            usuario: userController.text.trim(),
                            contrasena: passController.text,
                            idEmpresa: selectedEmpresas,
                            idSucursal: selectedSucursales,
                            permisos: selectedPermisos,
                          );

                          await ref.read(usuarioViewModelProvider.notifier).editUsuario(updatedUser);
                          if (context.mounted) Navigator.pop(context);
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
