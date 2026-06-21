import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../tipo_activo/presentation/views/tipo_activo_list_page.dart';
import '../../../tipo_proveedor/presentation/views/tipo_proveedor_list_page.dart';
import '../../../proveedores/presentation/views/proveedor_list_page.dart';
import '../../../activos/presentation/views/activo_list_page.dart';
import '../../../dashboard/presentation/views/dashboard_page.dart';
import '../../../mantenimiento/presentation/views/mantenimiento_list_page.dart';
import '../../../transferencias/presentation/views/transferencia_list_page.dart';
import '../../../alertas/presentation/views/alerta_config_page.dart';
import '../../../configuracion/presentation/views/configuracion_page.dart';
import '../../../usuarios/presentation/providers/auth_provider.dart';

class MainMenuPage extends ConsumerStatefulWidget {
  const MainMenuPage({super.key});

  @override
  ConsumerState<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends ConsumerState<MainMenuPage> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 768;

    final currentUser = ref.watch(currentUserProvider);
    
    final canViewDashboard = currentUser?.hasPermission('VER_DASHBOARD') ?? false;
    final canViewActivos = currentUser?.hasPermission('VER_ACTIVOS') ?? false;
    final canViewTiposActivos = currentUser?.hasPermission('VER_TIPOS_ACTIVOS') ?? false;
    final canViewProveedores = currentUser?.hasPermission('VER_PROVEEDORES') ?? false;
    final canViewTiposProveedores = currentUser?.hasPermission('VER_TIPOS_PROVEEDORES') ?? false;
    final canViewMantenimientos = currentUser?.hasPermission('VER_MANTENIMIENTOS') ?? false;
    final canViewTransferencias = currentUser?.hasPermission('VER_TRANSFERENCIAS') ?? false;
    final canViewAlertas = currentUser?.hasPermission('VER_ALERTAS') ?? false;
    final canViewConfiguracion = currentUser?.hasPermission('VER_CONFIGURACION') ?? false;

    // Filter pages and menus dynamically
    final pages = [
      if (canViewDashboard) const DashboardPage(),
      if (canViewActivos) const ActivoListPage(),
      if (canViewTiposActivos) const TipoActivoListPage(),
      if (canViewProveedores) const ProviderListPage(),
      if (canViewTiposProveedores) const TipoProveedorListPage(),
      if (canViewMantenimientos) const MantenimientoListPage(),
      if (canViewTransferencias) const TransferenciaListPage(),
      if (canViewAlertas) const AlertaConfigPage(),
      if (canViewConfiguracion) const ConfiguracionPage(),
      if (!canViewDashboard &&
          !canViewActivos &&
          !canViewTiposActivos &&
          !canViewProveedores &&
          !canViewTiposProveedores &&
          !canViewMantenimientos &&
          !canViewTransferencias &&
          !canViewAlertas &&
          !canViewConfiguracion)
        const Scaffold(
          body: Center(
            child: Text(
              'No tienes permisos para ver ninguna sección. Contacta al administrador.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
    ];

    final menuItems = [
      if (canViewDashboard)
        {
          'title': 'Dashboard y Reportes',
          'icon': Icons.dashboard_outlined,
        },
      if (canViewActivos)
        {
          'title': 'Activos',
          'icon': Icons.inventory_2_outlined,
        },
      if (canViewTiposActivos)
        {
          'title': 'Tipos de Activos',
          'icon': Icons.category_outlined,
        },
      if (canViewProveedores)
        {
          'title': 'Proveedores',
          'icon': Icons.handyman_outlined,
        },
      if (canViewTiposProveedores)
        {
          'title': 'Tipos de Proveedor',
          'icon': Icons.business_center_outlined,
        },
      if (canViewMantenimientos)
        {
          'title': 'Órdenes de Trabajo',
          'icon': Icons.assignment_outlined,
        },
      if (canViewTransferencias)
        {
          'title': 'Transferencias',
          'icon': Icons.swap_horiz_outlined,
        },
      if (canViewAlertas)
        {
          'title': 'Alertas',
          'icon': Icons.notifications_outlined,
        },
      if (canViewConfiguracion)
        {
          'title': 'Configuración',
          'icon': Icons.settings_outlined,
        },
    ];

    // Safe bounds check for active index
    final activeIndex = _selectedIndex >= pages.length ? 0 : _selectedIndex;

    return Scaffold(
      drawer: isMobile
          ? Drawer(
              child: Material(
                color: isDark ? const Color(0xFF272727) : const Color(0xFFFFFFFF),
                child: _buildSidebarContent(context, isMobile: true, menuItems: menuItems),
              ),
            )
          : null,
      body: Row(
        children: [
          if (!isMobile) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _isSidebarCollapsed ? 64 : 240,
              color: isDark ? const Color(0xFF272727) : const Color(0xFFFFFFFF),
              child: Material(
                color: Colors.transparent,
                child: _buildSidebarContent(context, isMobile: false, menuItems: menuItems),
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0),
            ),
          ],
          Expanded(
            child: pages[activeIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent(
    BuildContext context, {
    required bool isMobile,
    required List<Map<String, dynamic>> menuItems,
  }) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sidebar Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
          child: Row(
            mainAxisAlignment: _isSidebarCollapsed && !isMobile
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              if (!_isSidebarCollapsed || isMobile) ...[
                Expanded(
                  child: Text(
                    'CMMS Grupo Grec',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
              if (!isMobile)
                IconButton(
                  icon: Icon(
                    _isSidebarCollapsed ? Icons.menu_open : Icons.menu,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha(150),
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarCollapsed = !_isSidebarCollapsed;
                    });
                  },
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 8),
        
        Expanded(
          child: ListView.builder(
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              final isSelected = _selectedIndex == index;
              final primary = Theme.of(context).colorScheme.primary;
              final onSurface = Theme.of(context).colorScheme.onSurface;

              if (_isSidebarCollapsed && !isMobile) {
                return Tooltip(
                  message: item['title'],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                    child: InkWell(
                      onTap: () {
                        setState(() => _selectedIndex = index);
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary.withAlpha(30)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                          border: isSelected
                              ? Border(left: BorderSide(color: primary, width: 2))
                              : null,
                        ),
                        child: Icon(
                          item['icon'],
                          size: 20,
                          color: isSelected ? primary : onSurface.withAlpha(150),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                child: Material(
                  color: isSelected ? primary.withAlpha(26) : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      if (isMobile) Navigator.pop(context);
                    },
                    child: Container(
                      decoration: isSelected
                          ? BoxDecoration(
                              border: Border(
                                left: BorderSide(color: primary, width: 3),
                              ),
                            )
                          : null,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            item['icon'],
                            size: 18,
                            color: isSelected ? primary : onSurface.withAlpha(160),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            item['title'],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              color: isSelected ? primary : onSurface.withAlpha(200),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        // Cerrar Sesión
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () => ref.read(authServiceProvider).logout(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.error),
                    if (!_isSidebarCollapsed || isMobile) ...[
                      const SizedBox(width: 12),
                      Text(
                        'Cerrar Sesión',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // Sidebar Footer / Theme switcher
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: _isSidebarCollapsed && !isMobile
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              if (!_isSidebarCollapsed || isMobile) ...[
                Text(
                  'Tema Oscuro',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha(160),
                  ),
                ),
              ],
              Switch(
                value: isDark,
                activeTrackColor: Theme.of(context).colorScheme.primary,
                onChanged: (val) {
                  ref.read(themeProvider.notifier).state =
                      val ? ThemeMode.dark : ThemeMode.light;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
