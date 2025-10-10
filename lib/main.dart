import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yerase/bloc/calorie_calculator/calorie_calculator_bloc.dart';
import 'package:yerase/repositories/get_me_repository.dart';
import 'package:yerase/repositories/package_repository.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/category/category_bloc.dart';
import 'bloc/course/course_bloc.dart';
import 'bloc/course/course_detail_bloc.dart';
import 'bloc/ecommerce-transaction/ecommerce_payment_bloc.dart';
import 'bloc/shop/cart/cart_bloc.dart';
import 'bloc/shop/categories/category_bloc.dart';
import 'bloc/shop/items/item_bloc.dart';
import 'bloc/meal-plans/meal_plans_bloc.dart';
import 'bloc/meal-plans/meal_plan_detail_bloc.dart';
import 'bloc/audiobooks/audiobook_bloc.dart';
import 'bloc/audiobooks/playlist_bloc.dart';
import 'bloc/shop/wishlist/wishlist_bloc.dart';
import 'bloc/todo/todo_bloc.dart';
import 'bloc/package-plan/package_plan_bloc.dart';
import 'bloc/package_subscription_bloc/package_subscription_bloc.dart';
import 'bloc/payment-methods/payment_methods_bloc.dart';
import 'bloc/get-me/user_profile_cubit.dart';
import 'bloc/subscription/subscription_bloc.dart';
import 'bloc/profile/profile_bloc.dart';
import 'bloc/subscription-transaction/transaction_bloc.dart';
import 'config/router.dart';
import 'config/theme.dart';
import 'dependency_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  registerDependencies();
  runApp(MainApp(prefs: prefs));
}

class MainApp extends StatelessWidget {
  final SharedPreferences prefs;

  MainApp({Key? key, required this.prefs}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PackageRepository>(
      create: (context) => serviceLocator<PackageRepository>(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => serviceLocator<AuthBloc>()),
          BlocProvider(create: (context) => serviceLocator<CourseBloc>()),
          BlocProvider(create: (context) => serviceLocator<CourseDetailBloc>()),
          BlocProvider(create: (context) => serviceLocator<CategoryBloc>()),
          BlocProvider(create: (context) => serviceLocator<ShopCategoryBloc>()),
          BlocProvider(create: (context) => serviceLocator<ShopItemBloc>()),
          BlocProvider(create: (context) => serviceLocator<WishlistBloc>()),
          BlocProvider(create: (context) => serviceLocator<CartBloc>()),
          BlocProvider(create: (context) => serviceLocator<MealPlanBloc>()),
          BlocProvider(create: (context) => serviceLocator<MealPlanDetailBloc>()),
          BlocProvider(create: (context) => serviceLocator<AudioBookBloc>()),
          BlocProvider(create: (context) => serviceLocator<PlaylistBloc>()),
          BlocProvider(create: (context) => serviceLocator<TodoBloc>()),
          BlocProvider(create: (context) => serviceLocator<PackagePlanBloc>()),
          BlocProvider(create: (context) => serviceLocator<PackageSubscriptionBloc>()),
          BlocProvider(create: (context) => serviceLocator<PaymentMethodsBloc>()),
          BlocProvider<UserProfileCubit>(create: (context) => UserProfileCubit(RepositoryProvider.of<UserProfileRepository>(context))),
          BlocProvider(create: (context) => serviceLocator<SubscriptionBloc>()),
          BlocProvider(create: (context) => serviceLocator<ProfileBloc>()),
          BlocProvider(create: (context) => serviceLocator<TransactionBloc>()),
          BlocProvider(create: (context) => serviceLocator<EcommercePaymentBloc>()),
          BlocProvider(create: (context) => serviceLocator<CalorieCalculatorBloc>()),
        ],
        child: ResponsiveApp(
          builder: (context) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: goRouter,
              theme: themeData(),
            );
          },
        ),
      ),
    );
  }
}
