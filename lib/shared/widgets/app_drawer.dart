import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Drawer(
      backgroundColor: Colors.transparent,
      width: 270,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A6B6B),
              Color(0xFF0D9488),
              Color(0xFF0FB8A0),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Logo / Header ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/gerb_icon.png',
                      width: 56,
                      height: 56,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOSHLAR ISHLARI',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'AGENTLIGI',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
              const SizedBox(height: 12),

              // ── Asosiy menyu ────────────────────────────────────────
              _DrawerItem(
                icon: Icons.dashboard_outlined,
                label: 'Dashboard',
                route: '/home',
                activeRoute: location,
              ),
              _DrawerItem(
                icon: Icons.people_outline,
                label: 'Yoshlar',
                route: '/home/youth',
                activeRoute: location,
              ),
              _DrawerItem(
                icon: Icons.description_outlined,
                label: 'Individual rejalar',
                route: '/home/plans',
                activeRoute: location,
              ),
              _DrawerItem(
                icon: Icons.calendar_today_outlined,
                label: 'Uchrashuvlar',
                route: '/home/meetings',
                activeRoute: location,
              ),

              const Spacer(),

              Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
              const SizedBox(height: 8),

              // ── Sozlamalar (pastda) ──────────────────────────────────
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: 'Sozlamalar',
                route: '/home/profile',
                activeRoute: location,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String activeRoute;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.activeRoute,
  });

  bool get _isActive =>
      activeRoute == route || activeRoute.startsWith('$route/');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            Navigator.of(context).pop();
            // Plans is not a bottom-nav tab — push so back button works
            if (route.startsWith('/home/plans')) {
              context.push(route);
            } else {
              context.go(route);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: _isActive
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: Colors.white.withValues(
                    alpha: _isActive ? 1.0 : 0.65,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        _isActive ? FontWeight.w600 : FontWeight.w400,
                    color: Colors.white.withValues(
                      alpha: _isActive ? 1.0 : 0.75,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
