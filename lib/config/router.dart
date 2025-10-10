import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yerase/data/user_model.dart';
import 'package:yerase/presentation/screens/account_activation_screen.dart';
import 'package:yerase/presentation/screens/age_selector_screen.dart';
import 'package:yerase/presentation/screens/course_detail_screen.dart';
import 'package:yerase/presentation/screens/gender_selector_screen.dart';
import 'package:yerase/presentation/screens/home_screen.dart';
import 'package:yerase/presentation/screens/login_sceen.dart';
import 'package:yerase/presentation/screens/meal_plan_detail_screen.dart';
import 'package:yerase/presentation/screens/meal_plan_list_screen.dart';
import 'package:yerase/presentation/screens/my_playlist_screen.dart';
import 'package:yerase/presentation/screens/my_progress_screen.dart';
import 'package:yerase/presentation/screens/playlist_detail_screen.dart';
import 'package:yerase/presentation/screens/playlist_player_screen.dart';
import 'package:yerase/presentation/screens/playlist_screen.dart';
import 'package:yerase/presentation/screens/recipe_screen.dart';
import 'package:yerase/presentation/screens/settings_screen.dart';
import 'package:yerase/presentation/screens/shopping_cart_screen.dart';
import 'package:yerase/presentation/screens/splash_screen.dart';
import 'package:yerase/presentation/screens/todo_screen.dart';
import 'package:yerase/presentation/screens/weight_selector_screen.dart';
import 'package:yerase/presentation/screens/wishlist_screen.dart';
import '../bloc/shop/cart/cart_bloc.dart';
import '../bloc/shop/items/item_detail_bloc.dart';
import '../dependency_injection.dart';
import '../presentation/screens/all_packages_screen.dart';
import '../presentation/screens/audio_player_screen.dart';
import '../presentation/screens/audiobook_library_screen.dart';
import '../presentation/screens/calorie_calculator_screen.dart';
import '../presentation/screens/cart_screen.dart';
import '../presentation/screens/change_password_screen.dart';
import '../presentation/screens/checkout_screen.dart';
import '../presentation/screens/course_list_screen.dart';
import '../presentation/screens/ecommerce_payment_confirmation_screen.dart';
import '../presentation/screens/edit_profile_screen.dart';
import '../presentation/screens/forgot_password_screen.dart';
import '../presentation/screens/my_playlists_screen.dart';
import '../presentation/screens/payment_methods_screen.dart';
import '../presentation/screens/playlist_details_screen.dart';
import '../presentation/screens/profile_screen.dart';
import '../presentation/screens/scaffold_with_nav.dart';
import '../presentation/screens/shop_item_detail_screen.dart';
import '../presentation/screens/shop_items_list_screen.dart';
import '../presentation/screens/subscription_detail_screen.dart';
import '../presentation/screens/transaction_history_screen.dart';
import '../presentation/tabs/home_tab.dart';
import '../repositories/package_repository.dart';

// class RouteName {
//   static const String splash = 'splash_screen';
//   static const String signUp = 'signup_screen';
//   static const String login = 'login_screen';
//   static const String forgotPassword = 'forgot_password_screen';
//   static const String genderSelector = 'gender_selector_screen';
//   static const String ageSelector = 'age_selector_screen';
//   static const String weightSelector = 'weight_selector_screen';
//   static const String activation = 'activation_code_screen';
//   static const String home = 'home_screen';
//   static const String courseDetail = 'course_detail_screen';
//   //static const String editProfile = 'edit_profile_screen';
//   static const String settings = 'settings_screen';
//   static const String shoppingCart = 'shopping_cart_screen';
//   static const String checkout = 'checkout_screen';
//   static const String recipe = 'recipe_screen';
//   static const String mealPlan = 'meal_plan_screen';
//   static const String mealPlanDetail = 'meal_plan_detail_screen';
//   static const String audioBooks = 'audiobook_library_screen';
//   static const String audioPlayer = 'audio_player_screen';
//   static const String playlist = 'playlist_screen';
//   static const String playlists = 'my_playlists_screen';
//   static const String playlistDetail = 'playlist_detail_screen';
//   static const String playlistPlayer = 'playlist_player_screen';
//   static const String myPlaylist = 'my_playlist_screen';
//   static const String playlistDetails = 'playlist_details_screen';
//   static const String todo = 'todo_screen';
//   static const String myProgress = 'my_progress_screen';
//   static const String profile = 'profile';
//   static const String editProfile = 'editProfile';
//   static const String changePassword = 'changePassword';
//   static const String packages = 'packages';
//   static const String subscriptionDetail = 'subscriptionDetail';
//   static const String transactionHistory = 'transactionHistory';
//   static const String aboutUs = 'aboutUs';
//   static const String courses = 'courses';
//   static const String mealplans = 'mealplans';
//   static const String items = 'shop_items_list_screen';
//   static const String itemsDetail = 'shop_item_detail_screen';
//   static const String wishlistScreen = 'wishlist_screen';
//   static const String cartScreen = 'cart_screen';
//   static const String ecommercePaymentConfirmation = 'ecommerce_payment_confirmation_screen';
//   static const String paymentMethods = 'payment_methods_screen';
// }

class RouteName {
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String genderSelector = '/gender-selector';
  static const String ageSelector = '/age-selector';
  static const String weightSelector = '/weight-selector';
  static const String activation = '/activation';

  // Shell Routes
  static const String home = '/home';
  static const String courses = '/courses';
  static const String items = '/shop';
  static const String audioBooks = '/audiobooks';

  // Top-level routes
  static const String courseDetail = '/courseDetail';
  static const String settings = '/settings';
  static const String checkout = '/checkout';
  static const String shoppingCart = '/shoppingCart';
  static const String recipe = '/recipe';
  static const String mealplans = '/meal-plans';
  static const String mealPlanDetail = 'detail';
  static const String audioPlayer = '/audioPlayer';
  static const String playlist = '/playlist';
  static const String playlistDetail = '/playlistDetail';
  static const String playlistPlayer = '/playlistPlayer';
  static const String myPlaylist = '/myPlaylist';
  static const String playlists = '/playlists';
  static const String playlistDetails = 'playlistDetails';
  static const String todo = '/todo';
  static const String myProgress = '/myProgress';
  static const String profile = '/profile';
  static const String editProfile = 'edit-profile';
  static const String changePassword = 'change-password';
  static const String packages = '/package-plans';
  static const String subscriptionDetail = 'subscription';
  static const String transactionHistory = 'transactions';
  static const String itemsDetail = '/item';
  static const String wishlistScreen = '/wishlist';
  static const String cartScreen = '/cart';
  static const String ecommercePaymentConfirmation = '/payment-confirmation';
  static const String paymentMethods = '/payment-methods';
  static const String calorieCalculator = '/calorie-calculator';
}


// final goRouter = GoRouter(
//   initialLocation: '/',
//   routes: [
//     GoRoute(
//       path: '/',
//       name: RouteName.splash,
//       builder: (context, state) => const SplashScreen(),
//       redirect: (context, state) async {
//         final prefs = await SharedPreferences.getInstance();
//
//         final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
//
//         if (!hasSeenOnboarding) {
//           return null;
//         }
//
//         final bool accountCreated = prefs.getBool('accountCreated') ?? false;
//         if (accountCreated) {
//           return '/home';
//         } else {
//           return '/login';
//         }
//       },
//     ),
//     GoRoute(
//       path: '/login',
//       name: RouteName.login,
//       builder: (context, state) => const LoginSceen(),
//     ),
//     GoRoute(
//       path: '/forgot-password',
//       name: RouteName.forgotPassword,
//       builder: (context, state) => const ForgotPasswordScreen(),
//     ),
//     GoRoute(
//       path: '/genderSelector',
//       name: RouteName.genderSelector,
//       builder: (context, state) => GenderSelectorScreen(
//         userModel: state.extra as UserModel,
//       ),
//     ),
//     GoRoute(
//       path: '/ageSelector',
//       name: RouteName.ageSelector,
//       builder: (context, state) => AgeSelectorScreen(
//         userModel: state.extra as UserModel,
//       ),
//     ),
//     GoRoute(
//       path: '/weightSelector',
//       name: RouteName.weightSelector,
//       builder: (context, state) => WeightSelectorScreen(
//         userModel: state.extra as UserModel,
//       ),
//     ),
//     GoRoute(
//       path: '/activation',
//       name: RouteName.activation,
//       builder: (context, state) {
//         final extra = state.extra as Map<String, dynamic>?;
//         final email = extra?['email'] as String? ?? '';
//         return ActivationCodeScreen(email: email);
//       },
//     ),
//     GoRoute(
//       path: '/home',
//       name: RouteName.home,
//       builder: (context, state) => const HomeScreen(),
//       routes: [
//         GoRoute(
//           path: 'courseDetail', // No path parameter for courseId here
//           name: RouteName.courseDetail,
//           builder: (context, state) {
//             // Extract courseId from the 'extra' field
//             final String courseId = state.extra as String? ?? '0'; // Cast and provide fallback
//             return CourseDetailScreen(courseId: courseId);
//           },
//         ),
//         // GoRoute(
//         //   path: 'editProfile',
//         //   name: RouteName.editProfile,
//         //   builder: (context, state) => const ProfileEditScreen(),
//         // ),
//         GoRoute(
//           path: 'settings',
//           name: RouteName.settings,
//           builder: (context, state) => const SettingsScreen(),
//         ),
//         GoRoute(
//           path: 'checkout',
//           name: RouteName.checkout,
//           builder: (context, state) => const CheckoutScreen(),
//         ),
//         GoRoute(
//           path: 'shoppingCart',
//           name: RouteName.shoppingCart,
//           builder: (context, state) => const ShoppingCartScreen(),
//         ),
//         GoRoute(
//           path: 'recipe',
//           name: RouteName.recipe,
//           builder: (context, state) => const RecipeScreen(),
//         ),
//         // GoRoute(
//         //   path: 'mealPlan',
//         //   name: RouteName.mealPlan,
//         //   builder: (context, state) => const MealPlanScreen(),
//         // ),
//         GoRoute(
//           path: 'playlist',
//           name: RouteName.playlist,
//           builder: (context, state) => const PlaylistScreen(),
//         ),
//         GoRoute(
//           path: 'playlistDetail',
//           name: RouteName.playlistDetails,
//           builder: (context, state) => const PlaylistDetailScreen(),
//         ),
//         GoRoute(
//           path: 'playlistPlayer',
//           name: RouteName.playlistPlayer,
//           builder: (context, state) => const PlaylistPlayerScreen(),
//         ),
//         GoRoute(
//           path: 'myPlaylist',
//           name: RouteName.myPlaylist,
//           builder: (context, state) => const MyPlaylistScreen(),
//         ),
//         GoRoute(
//           path: 'todo',
//           name: RouteName.todo,
//           builder: (context, state) => const TodoScreen(),
//         ),
//         GoRoute(
//           path: 'myProgress',
//           name: RouteName.myProgress,
//           builder: (context, state) => const MyProgressScreen(),
//         ),
//       ],
//     ),
//     GoRoute(
//         name: RouteName.profile,
//         path: '/profile',
//         builder: (context, state) => const ProfileScreen(),
//         routes: [
//           GoRoute(
//             name: RouteName.editProfile,
//             path: 'edit-profile',
//             builder: (context, state) => const EditProfileScreen(),
//           ),
//           GoRoute(
//             name: RouteName.changePassword,
//             path: 'change-password',
//             builder: (context, state) => const ChangePasswordScreen(),
//           ),
//           GoRoute(
//             name: RouteName.subscriptionDetail,
//             path: 'subscription',
//             builder: (context, state) => const SubscriptionDetailScreen(),
//           ),
//           GoRoute(
//             name: RouteName.transactionHistory,
//             path: 'transactions',
//             builder: (context, state) => const TransactionHistoryScreen(),
//           ),
//           // GoRoute(
//           //   name: RouteName.aboutUs, // If you make the 'About Us' a separate screen
//           //   path: 'about-us',
//           //   builder: (context, state) => const AboutUsScreen(), // Create this screen
//           // ),
//         ]
//     ),
//     GoRoute(
//         name: RouteName.courses,
//         path: '/courses',
//         builder: (context, state) => const CourseListScreen(),
//         // routes: [
//         //   GoRoute(
//         //     name: RouteName.editProfile,
//         //     path: 'edit-profile',
//         //     builder: (context, state) => const EditProfileScreen(),
//         //   ),
//         //   GoRoute(
//         //     name: RouteName.changePassword,
//         //     path: 'change-password',
//         //     builder: (context, state) => const ChangePasswordScreen(),
//         //   ),
//         //   GoRoute(
//         //     name: RouteName.subscriptionDetail,
//         //     path: 'subscription',
//         //     builder: (context, state) => const SubscriptionDetailScreen(),
//         //   ),
//         //   GoRoute(
//         //     name: RouteName.transactionHistory,
//         //     path: 'transactions',
//         //     builder: (context, state) => const TransactionHistoryScreen(),
//         //   ),
//         //   // GoRoute(
//         //   //   name: RouteName.aboutUs, // If you make the 'About Us' a separate screen
//         //   //   path: 'about-us',
//         //   //   builder: (context, state) => const AboutUsScreen(), // Create this screen
//         //   // ),
//         // ]
//     ),
//     GoRoute(
//       name: RouteName.mealplans,
//       path: '/meal-plans',
//       builder: (context, state) => const MealPlanListScreen(),
//       routes: [
//         GoRoute(
//           path: 'mealPlanDetail', // No path parameter for courseId here
//           name: RouteName.mealPlanDetail,
//           builder: (context, state) {
//             // Extract courseId from the 'extra' field
//             final String mealPlanId = state.extra as String? ?? '0'; // Cast and provide fallback
//             return MealPlanDetailScreen(mealPlanId: mealPlanId);
//           },
//         ),
//         // GoRoute(
//         //   name: RouteName.changePassword,
//         //   path: 'change-password',
//         //   builder: (context, state) => const ChangePasswordScreen(),
//         // ),
//         // GoRoute(
//         //   name: RouteName.subscriptionDetail,
//         //   path: 'subscription',
//         //   builder: (context, state) => const SubscriptionDetailScreen(),
//         // ),
//         // GoRoute(
//         //   name: RouteName.transactionHistory,
//         //   path: 'transactions',
//         //   builder: (context, state) => const TransactionHistoryScreen(),
//         // ),
//         // // GoRoute(
//         // //   name: RouteName.aboutUs, // If you make the 'About Us' a separate screen
//         // //   path: 'about-us',
//         // //   builder: (context, state) => const AboutUsScreen(), // Create this screen
//         // // ),
//       ]
//     ),
//     GoRoute(
//         name: RouteName.packages,
//         path: '/package-plans',
//         builder: (context, state) => const AllPackagesScreen(),
//         routes: [
//           // GoRoute(
//           //   path: 'packagePlans', // No path parameter for courseId here
//           //   name: RouteName.mealPlanDetail,
//           //   builder: (context, state) {
//           //     // Extract courseId from the 'extra' field
//           //     final String mealPlanId = state.extra as String? ?? '0'; // Cast and provide fallback
//           //     return MealPlanDetailScreen(mealPlanId: mealPlanId);
//           //   },
//           // ),
//           // GoRoute(
//           //   name: RouteName.changePassword,
//           //   path: 'change-password',
//           //   builder: (context, state) => const ChangePasswordScreen(),
//           // ),
//           // GoRoute(
//           //   name: RouteName.subscriptionDetail,
//           //   path: 'subscription',
//           //   builder: (context, state) => const SubscriptionDetailScreen(),
//           // ),
//           // GoRoute(
//           //   name: RouteName.transactionHistory,
//           //   path: 'transactions',
//           //   builder: (context, state) => const TransactionHistoryScreen(),
//           // ),
//           // // GoRoute(
//           // //   name: RouteName.aboutUs, // If you make the 'About Us' a separate screen
//           // //   path: 'about-us',
//           // //   builder: (context, state) => const AboutUsScreen(), // Create this screen
//           // // ),
//         ]
//     ),
//     GoRoute(
//         name: RouteName.audioBooks,
//         path: '/audiobooks',
//         builder: (context, state) => const AudiobookLibraryScreen(),
//         routes: [
//           GoRoute(
//             path: 'player', // No path parameter for courseId here
//             name: RouteName.audioPlayer,
//             builder: (context, state) => const AudioPlayerScreen(),
//           ),
//           GoRoute(
//             name: RouteName.playlists,
//             path: '/playlists',
//             builder: (context, state) => const MyPlaylistsScreen(),
//           ),
//           GoRoute(
//             name: RouteName.playlistDetails,
//             path: 'playlistDetails/:playlistId', // Full path will be /audiobooks/details/:playlistId
//             builder: (context, GoRouterState state) {
//               final String playlistId = state.pathParameters['playlistId']!;
//               final String? initialPlaylistName;
//               if (state.extra is Map<String, dynamic>) {
//                 initialPlaylistName = (state.extra as Map<String, dynamic>)['initialPlaylistName'] as String?;
//               } else {
//                 initialPlaylistName = null;
//               }
//               return PlaylistDetailsScreen(
//                 playlistId: playlistId,
//                 initialPlaylistName: initialPlaylistName,
//               );
//             },
//           ),
//           // GoRoute(
//           //   name: RouteName.transactionHistory,
//           //   path: 'transactions',
//           //   builder: (context, state) => const TransactionHistoryScreen(),
//           // ),
//           // // GoRoute(
//           // //   name: RouteName.aboutUs, // If you make the 'About Us' a separate screen
//           // //   path: 'about-us',
//           // //   builder: (context, state) => const AboutUsScreen(), // Create this screen
//           // // ),
//         ]
//     ),
//     GoRoute(
//       name: RouteName.items,
//       path: '/shop',
//       builder: (context, state) => const ShopItemListScreen(),
//       routes: [
//         GoRoute(
//           path: 'item/:itemId',
//           name: RouteName.itemsDetail,
//           builder: (context, state) {
//             final String itemId = state.pathParameters['itemId'] ?? '';
//             if (itemId.isEmpty) {
//               return const Scaffold(body: Center(child: Text("Error: Item ID is missing.")));
//             }
//
//             // This setup is PERFECT
//             return BlocProvider(
//               create: (context) => serviceLocator<ShopItemDetailBloc>(),
//               child: ShopItemDetailScreen(itemId: itemId),
//             );
//           },
//         ),
//         GoRoute(
//           path: 'wishlist',
//           name: RouteName.cartScreen,
//           builder: (context, state) => const CartScreen(),
//         ),
//         GoRoute(
//           path: '/payment-confirmation',
//           name: RouteName.ecommercePaymentConfirmation, // Add this to RouteName class
//           builder: (context, state) {
//             // Extract parameters passed during navigation
//             final extra = state.extra as Map<String, dynamic>?;
//             final totalPrice = extra?['totalPrice'] as double? ?? 0.0;
//             final totalItems = extra?['totalItems'] as int? ?? 0;
//
//             return RepositoryProvider(
//               create: (context) => serviceLocator<PackageRepository>(),
//               child: PaymentConfirmationScreen(
//                 totalPrice: totalPrice,
//                 totalItems: totalItems,
//               ),
//             );
//           },
//         ),
//
//       ],
//     ),
//     GoRoute(
//       name: RouteName.paymentMethods,
//       path: '/payment-methods',
//       builder: (context, state) => const PaymentMethodsScreen(),
//       routes: [
//         // GoRoute(
//         //   path: 'item/:itemId',
//         //   name: RouteName.itemsDetail,
//         //   builder: (context, state) {
//         //     final String itemId = state.pathParameters['itemId'] ?? '';
//         //     if (itemId.isEmpty) {
//         //       return const Scaffold(body: Center(child: Text("Error: Item ID is missing.")));
//         //     }
//         //
//         //     // This setup is PERFECT
//         //     return BlocProvider(
//         //       create: (context) => serviceLocator<ShopItemDetailBloc>(),
//         //       child: ShopItemDetailScreen(itemId: itemId),
//         //     );
//         //   },
//         // ),
//       ],
//     )
//   ],
// );

// Navigator keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Shell');

final goRouter = GoRouter(
  initialLocation: RouteName.splash,
  navigatorKey: _rootNavigatorKey,
  routes: [
    // --- 1. SHELL ROUTE (for screens with bottom nav bar) ---
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: RouteName.home,
          name: 'shell_home', // Unique name
          builder: (context, state) => const HomeTab(),
        ),
        GoRoute(
          path: RouteName.courses,
          name: 'shell_courses', // Unique name
          builder: (context, state) => const CourseListScreen(),
        ),
        GoRoute(
          path: RouteName.items,
          name: 'shell_items', // Unique name
          builder: (context, state) => const ShopItemListScreen(),
        ),
        // Audiobook route REMOVED from ShellRoute
      ],
    ),

    // --- 2. TOP-LEVEL ROUTES (for screens without bottom nav bar) ---
    GoRoute(
      path: RouteName.splash,
      name: RouteName.splash,
      builder: (context, state) => const SplashScreen(),
      redirect: (context, state) async {
        final prefs = await SharedPreferences.getInstance();
        final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
        if (!hasSeenOnboarding) {
          return null;
        }
        final bool accountCreated = prefs.getBool('accountCreated') ?? false;
        return accountCreated ? RouteName.home : RouteName.login;
      },
    ),
    GoRoute(
      path: RouteName.login,
      name: RouteName.login,
      builder: (context, state) => const LoginSceen(),
    ),
    // Audiobook route ADDED as a Top-Level Route
    GoRoute(
        path: RouteName.audioBooks,
        name: RouteName.audioBooks,
        builder: (context, state) => const AudiobookLibraryScreen(),
        routes: [
          // You can define sub-routes for the audio player here if needed
        ]
    ),
    GoRoute(
        path: RouteName.profile,
        name: RouteName.profile,
        builder: (context, state) => const ProfileScreen(),
        routes: [
          GoRoute(name: RouteName.editProfile, path: RouteName.editProfile, builder: (context, state) => const EditProfileScreen()),
          GoRoute(name: RouteName.changePassword, path: RouteName.changePassword, builder: (context, state) => const ChangePasswordScreen()),
          GoRoute(name: RouteName.subscriptionDetail, path: RouteName.subscriptionDetail, builder: (context, state) => const SubscriptionDetailScreen()),
          GoRoute(name: RouteName.transactionHistory, path: RouteName.transactionHistory, builder: (context, state) => const TransactionHistoryScreen()),
        ]),
    GoRoute(
      path: RouteName.mealplans,
      name: RouteName.mealplans,
      builder: (context, state) => const MealPlanListScreen(),
      routes: [
        GoRoute(
          path: '${RouteName.mealPlanDetail}/:mealPlanId',
          name: RouteName.mealPlanDetail,
          builder: (context, state) => MealPlanDetailScreen(mealPlanId: state.pathParameters['mealPlanId']!),
        ),
      ],
    ),
    GoRoute(path: '${RouteName.courseDetail}/:courseId', name: RouteName.courseDetail, builder: (context, state) => CourseDetailScreen(courseId: state.pathParameters['courseId']!)),
    GoRoute(path: '${RouteName.itemsDetail}/:itemId', name: RouteName.itemsDetail, builder: (context, state) => BlocProvider(create: (context) => serviceLocator<ShopItemDetailBloc>(), child: ShopItemDetailScreen(itemId: state.pathParameters['itemId']!))),

    // All other top-level screens
    GoRoute(path: RouteName.forgotPassword, name: RouteName.forgotPassword, builder: (context, state) => const ForgotPasswordScreen()),
    GoRoute(path: RouteName.genderSelector, name: RouteName.genderSelector, builder: (context, state) => GenderSelectorScreen(userModel: state.extra as UserModel)),
    GoRoute(path: RouteName.ageSelector, name: RouteName.ageSelector, builder: (context, state) => AgeSelectorScreen(userModel: state.extra as UserModel)),
    GoRoute(path: RouteName.weightSelector, name: RouteName.weightSelector, builder: (context, state) => WeightSelectorScreen(userModel: state.extra as UserModel)),
    GoRoute(path: RouteName.activation, name: RouteName.activation, builder: (context, state) => ActivationCodeScreen(email: (state.extra as Map<String, dynamic>)['email'])),
    GoRoute(path: RouteName.settings, name: RouteName.settings, builder: (context, state) => const SettingsScreen()),
    GoRoute(path: RouteName.checkout, name: RouteName.checkout, builder: (context, state) => const CheckoutScreen()),
    GoRoute(path: RouteName.shoppingCart, name: RouteName.shoppingCart, builder: (context, state) => const ShoppingCartScreen()),
    GoRoute(path: RouteName.recipe, name: RouteName.recipe, builder: (context, state) => const RecipeScreen()),
    GoRoute(path: RouteName.playlist, name: RouteName.playlist, builder: (context, state) => const PlaylistScreen()),
    GoRoute(path: RouteName.playlistDetail, name: RouteName.playlistDetail, builder: (context, state) => const PlaylistDetailScreen()),
    GoRoute(path: RouteName.playlistPlayer, name: RouteName.playlistPlayer, builder: (context, state) => const PlaylistPlayerScreen()),
    GoRoute(path: RouteName.myPlaylist, name: RouteName.myPlaylist, builder: (context, state) => const MyPlaylistScreen()),
    GoRoute(path: RouteName.todo, name: RouteName.todo, builder: (context, state) => const TodoScreen()),
    GoRoute(path: RouteName.myProgress, name: RouteName.myProgress, builder: (context, state) => const MyProgressScreen()),
    GoRoute(path: RouteName.packages, name: RouteName.packages, builder: (context, state) => const AllPackagesScreen()),
    GoRoute(path: RouteName.audioPlayer, name: RouteName.audioPlayer, builder: (context, state) => const AudioPlayerScreen()),
    GoRoute(path: RouteName.playlists, name: RouteName.playlists, builder: (context, state) => const MyPlaylistsScreen()),
    GoRoute(path: RouteName.cartScreen, name: RouteName.cartScreen, builder: (context, state) => const CartScreen()),
    GoRoute(path: RouteName.wishlistScreen, name: RouteName.wishlistScreen, builder: (context, state) => const WishlistScreen()),
    GoRoute(path: RouteName.paymentMethods, name: RouteName.paymentMethods, builder: (context, state) => const PaymentMethodsScreen()),
    GoRoute(
        path: '${RouteName.playlists}/${RouteName.playlistDetails}/:playlistId',
        name: RouteName.playlistDetails,
        builder: (context, GoRouterState state) {
          final playlistId = state.pathParameters['playlistId']!;
          final initialPlaylistName = (state.extra as Map<String, dynamic>?)?['initialPlaylistName'] as String?;
          return PlaylistDetailsScreen(playlistId: playlistId, initialPlaylistName: initialPlaylistName);
        }),
    GoRoute(
        path: RouteName.ecommercePaymentConfirmation,
        name: RouteName.ecommercePaymentConfirmation,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final totalPrice = extra?['totalPrice'] as double? ?? 0.0;
          final totalItems = extra?['totalItems'] as int? ?? 0;
          return RepositoryProvider(create: (context) => serviceLocator<PackageRepository>(), child: PaymentConfirmationScreen(totalPrice: totalPrice, totalItems: totalItems));
        }),
    GoRoute(
      path: RouteName.calorieCalculator,
      name: RouteName.calorieCalculator,
      builder: (context, state) => const CalorieCalculatorScreen(),
    ),
  ],
);