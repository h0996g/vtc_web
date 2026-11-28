import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/views/login_page.dart';
import '../../features/auth/presentation/views/register_admin_page.dart';
import '../../features/auth/presentation/views/register_driver_page.dart';
import '../../features/auth/presentation/cubit/driver_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../di/injection_container.dart';
import '../../features/dashboard/presentation/views/dashboard_shell.dart';
import '../../features/document_review/presentation/cubit/user_documents_cubit.dart';
import '../../features/document_review/presentation/views/document_review_detail_page.dart';
import '../../features/document_review/presentation/views/document_review_list_page.dart';
import '../../features/gift_card/presentation/views/create_gift_card_page.dart';
import '../../features/gift_card/presentation/views/gift_card_list_page.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/profile/presentation/views/profile_page.dart';
import '../../features/auth/presentation/views/change_password_page.dart';
import '../../features/wallet/presentation/views/wallet_management_page.dart';
import '../storage/secure_storage_service.dart';
import 'route_names.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.login,
    redirect: (context, state) async {
      final isLoggedIn = await SecureStorageService.isLoggedIn();
      final isLoginPage = state.matchedLocation == RouteNames.login;
      if (!isLoggedIn && !isLoginPage) return RouteNames.login;
      if (isLoggedIn && isLoginPage) return RouteNames.giftCards;
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => DashboardShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.giftCards,
            pageBuilder: (context, state) => const NoTransitionPage(child: GiftCardListPage()),
          ),
          GoRoute(
            path: RouteNames.createGiftCard,
            pageBuilder: (context, state) => const NoTransitionPage(child: CreateGiftCardPage()),
          ),
          GoRoute(
            path: RouteNames.wallet,
            pageBuilder: (context, state) => const NoTransitionPage(child: WalletManagementPage()),
          ),
          GoRoute(
            path: RouteNames.createAdmin,
            pageBuilder: (context, state) => const NoTransitionPage(child: RegisterAdminPage()),
          ),
          GoRoute(
            path: RouteNames.createDriver,
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider(
                create: (_) => DriverCubit(sl<AuthRemoteDataSource>()),
                child: const RegisterDriverPage(),
              ),
            ),
          ),
          GoRoute(
            path: RouteNames.documentReview,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DocumentReviewListPage()),
          ),
          GoRoute(
            path: '${RouteNames.documentReview}/:userId',
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider(
                create: (_) => sl<UserDocumentsCubit>(),
                child: DocumentReviewDetailPage(
                  userId: state.pathParameters['userId']!,
                ),
              ),
            ),
          ),
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider(
                create: (_) => sl<ProfileCubit>(),
                child: const ProfilePage(),
              ),
            ),
          ),
          GoRoute(
            path: RouteNames.changePassword,
            pageBuilder: (context, state) => const NoTransitionPage(child: ChangePasswordPage()),
          ),
        ],
      ),
    ],
  );
}
