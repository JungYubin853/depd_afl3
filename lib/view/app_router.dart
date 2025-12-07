import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:depd_mvvm_2025/view/pages/bottom_navigation.dart';
import 'package:depd_mvvm_2025/view/pages/pages.dart';

/// Global router configuration for the application.
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    /// The main navigation shell with bottom tabs (Domestic, International, Menu).
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainWrapper(navigationShell: navigationShell);
      },
      branches: [
        /// ----------------------------------------------------------------------
        /// BRANCH 1 — DOMESTIC / HOME
        /// ----------------------------------------------------------------------
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'home',
              builder: (_, __) => const HomePage(),
            ),
          ],
        ),

        /// ----------------------------------------------------------------------
        /// BRANCH 2 — INTERNATIONAL
        /// ----------------------------------------------------------------------
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/international',
              name: 'international',
              builder: (_, __) => const InternationalPage(),
            ),
          ],
        ),

        /// ----------------------------------------------------------------------
        /// BRANCH 3 — MENU / PROFILE
        /// ----------------------------------------------------------------------
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/menu',
              name: 'menu',
              builder: (_, __) => const MenuPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
