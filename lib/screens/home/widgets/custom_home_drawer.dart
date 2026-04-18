import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/services/auth_service.dart';

class CustomHomeDrawer extends ConsumerStatefulWidget {
  const CustomHomeDrawer({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CustomHomeDrawer();
}

class _CustomHomeDrawer extends ConsumerState<CustomHomeDrawer> {
  final User? user = FirebaseAuth.instance.currentUser;

  // Reusable Tile Widget for cleaner code
  Widget _drawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    bool isSelected = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? (isSelected ? Colors.orange : null)),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: Colors.orange.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  // Separated Theme Toggler Logic
  Widget _themeToggler(WidgetRef ref) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: IconButton(
        key: ValueKey(ref.watch(themeProvider)),
        onPressed: () {
          final current = ref.read(themeProvider);
          ref.read(themeProvider.notifier).state = current == ThemeMode.dark
              ? ThemeMode.light
              : ThemeMode.dark;
        },
        icon: Icon(
          ref.watch(themeProvider) == ThemeMode.dark
              ? Icons.light_mode
              : Icons.dark_mode,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Drawer build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // 1. Premium Gradient Header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.deepOrange.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text(
              user?.displayName ?? "User",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(user?.email ?? "No Email"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : null,
                child: user?.photoURL == null
                    ? const Icon(Icons.person, size: 40, color: Colors.orange)
                    : null,
              ),
            ),
            otherAccountsPictures: [_themeToggler(ref)], // Refactored toggle
          ),

          // 2. Navigation Items
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  _drawerTile(
                    icon: Icons.home_rounded,
                    title: "Dashboard",
                    onTap: () => Navigator.pop(context),
                    isSelected: true, // Example highlight
                  ),
                  _drawerTile(
                    icon: Icons.settings_rounded,
                    title: "Settings",
                    onTap: () {},
                  ),
                  _drawerTile(
                    icon: Icons.analytics_rounded,
                    title: "Statistics",
                    onTap: () {},
                  ),
                  const Divider(),
                  _drawerTile(
                    icon: Icons.logout_rounded,
                    title: "Log Out",
                    onTap: () {
                      AuthService.logout(context);
                    },
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            ),
          ),

          // 3. Danger Zone (Footer)
          const Divider(),
          _drawerTile(
            icon: Icons.delete_forever_rounded,
            title: "Delete Account",
            onTap: () async {
              await AuthService.deleteAccount(context);
            },
            color: Colors.red,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
