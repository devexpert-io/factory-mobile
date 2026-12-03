import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../catalog/catalog_screen.dart';
import '../learning/my_courses_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../support/support_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.authController,
    this.initialIndex = 0,
  });

  final AuthController authController;
  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
  }

  Widget _buildActivePage(User user) {
    final apiClient = widget.authController.apiClient;
    return switch (_selectedIndex) {
      0 => CatalogScreen(
          apiClient: apiClient,
          onNavigateToCampus: () => _selectTab(1),
          onNavigateToOrders: () => _selectTab(2),
        ),
      1 => MyCoursesScreen(
          apiClient: apiClient,
          onExploreCatalog: () => _selectTab(0),
        ),
      2 => OrdersScreen(
          apiClient: apiClient,
          currentUser: user,
        ),
      3 => SupportScreen(
          apiClient: apiClient,
          currentUser: user,
        ),
      4 => ProfileScreen(authController: widget.authController),
      _ => CatalogScreen(apiClient: apiClient),
    };
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authController.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final isExtended = constraints.maxWidth >= 1080;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  key: const Key('home_navigation_rail'),
                  selectedIndex: _selectedIndex,
                  extended: isExtended,
                  onDestinationSelected: _selectTab,
                  labelType: isExtended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                    child: isExtended
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              _BrandMark(),
                              const SizedBox(width: 10),
                              const Text(
                                'Factory Campus',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          )
                        : _BrandMark(),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: IconButton(
                          tooltip: 'Cerrar sesión (${user.fullName})',
                          onPressed: () => widget.authController.logout(),
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: Text('Catálogo'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: Icon(Icons.school_rounded),
                      label: Text('Campus'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long_rounded),
                      label: Text('Pedidos'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.support_agent_outlined),
                      selectedIcon: Icon(Icons.support_agent_rounded),
                      label: Text('Soporte'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Perfil'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _buildActivePage(user)),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                _BrandMark(size: 30),
                const SizedBox(width: 10),
                const Text('Factory Campus'),
              ],
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => _selectTab(4),
                  borderRadius:
                      BorderRadius.circular(FactoryCampusTheme.pillRadius),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primary50,
                    child: Text(
                      user.avatarInitials,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: _buildActivePage(user),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: NavigationBar(
              key: const Key('home_navigation_bar'),
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Catálogo',
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school_rounded),
                  label: 'Campus',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Pedidos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.support_agent_outlined),
                  selectedIcon: Icon(Icons.support_agent_rounded),
                  label: 'Soporte',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary600,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.school_rounded,
        color: Colors.white,
        size: size * 0.58,
      ),
    );
  }
}
