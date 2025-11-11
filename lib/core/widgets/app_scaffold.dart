import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme_cubit.dart';

class AppScaffold extends StatelessWidget {
  final Widget child;
  const AppScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // For login route, show plain page (no dashboard chrome)
    final location = GoRouterState.of(context).uri.toString();

    if (location == '/login') {
      return child;
    }

    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      body: Row(
        children: [
          if (isWide)
            SizedBox(
              width: 260,
              child: _Sidebar(),
            ),
          Expanded(
            child: Column(
              children: [
                _TopBar(),
                Expanded(
                  child: Container(
                    color: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: !isWide ? Drawer(child: _Sidebar()) : null,
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeCubit = context.read<ThemeCubit>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          // Mobile menu
          if (MediaQuery.of(context).size.width < 900)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          Text(
            'Product Admin',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 24),
          // Search field
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                // optional: can hook into a SearchCubit or ProductCubit
                // For now, we expose a static field in ProductCubit for search.
              },
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: 'Toggle theme',
            icon: BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return Icon(state.isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined);
              },
            ),
            onPressed: () => themeCubit.toggleTheme(),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final current = GoRouterState.of(context).uri.toString();


    Widget navItem({
      required IconData icon,
      required String label,
      required String route,
    }) {
      final selected = current == route || (route == '/' && current == '/products');
      return ListTile(
        leading: Icon(icon, size: 20),
        title: Text(label),
        selected: selected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          context.go(route);
        },
      );
    }

    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          navItem(icon: Icons.grid_view_rounded, label: 'Products', route: '/'),
          navItem(icon: Icons.settings_outlined, label: 'Settings', route: '/settings-not-implemented'),
          const Spacer(),
          Text(
            'Mock Admin',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
