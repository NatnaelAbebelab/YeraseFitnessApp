import 'package:get_it/get_it.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/bloc/audiobooks/audiobook_bloc.dart';
import 'package:yerase/bloc/audiobooks/playlist_bloc.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/bloc/category/category_bloc.dart';
import 'package:yerase/bloc/course/course_bloc.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_bloc.dart';
import 'package:yerase/bloc/package-plan/package_plan_bloc.dart';
import 'package:yerase/bloc/shop/items/item_bloc.dart';
import 'package:yerase/bloc/shop/wishlist/wishlist_bloc.dart';
import 'package:yerase/bloc/subscription-transaction/transaction_bloc.dart';
import 'package:yerase/bloc/todo/todo_bloc.dart';
import 'package:yerase/bloc/package_subscription_bloc/package_subscription_bloc.dart';
import 'package:yerase/bloc/payment-methods/payment_methods_bloc.dart';
import 'package:yerase/bloc/subscription/subscription_bloc.dart';
import 'package:yerase/bloc/profile/profile_bloc.dart';

import 'package:yerase/core/connection/client.dart';
import 'package:yerase/repositories/calorie_calculator_repository.dart';
import 'package:yerase/repositories/get_me_repository.dart';
import 'package:yerase/repositories/reset_password_repository.dart';
import 'package:yerase/repositories/todo_repository.dart';
import 'package:yerase/repositories/package_repository.dart';
import 'bloc/calorie_calculator/calorie_calculator_bloc.dart';
import 'bloc/course/course_detail_bloc.dart';
import 'bloc/ecommerce-transaction/ecommerce_payment_bloc.dart';
import 'bloc/meal-plans/meal_plan_detail_bloc.dart';
import 'bloc/shop/cart/cart_bloc.dart';
import 'bloc/shop/categories/category_bloc.dart';
import 'bloc/shop/items/item_detail_bloc.dart';
import 'repositories/auth_repository.dart';
import 'repositories/course_repository.dart';
import 'repositories/ecommerce_repository.dart';
import 'repositories/meal_plan_repository.dart';
import 'repositories/audiobook_repository.dart';
import 'repositories/subscription_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/subscription_transaction_repository.dart';
import 'repositories/playlist_repository.dart';

final serviceLocator = GetIt.instance;

void registerDependencies() {
  // Register your HTTP client once
  serviceLocator.registerSingleton<InterceptedClient>(client);

  // Repositories registration
  serviceLocator.registerLazySingleton<AuthRepository>(
        () => AuthRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<CourseRepository>(
        () => CourseRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<ShopRepository>(
        () => ShopRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<MealPlanRepository>(
        () => MealPlanRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<AudioBookRepository>(
        () => AudioBookRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<TodoRepository>(
        () => TodoRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<PackageRepository>(
      () => PackageRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<UserProfileRepository>(
      () => UserProfileRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<SubscriptionRepository>(
      () => SubscriptionRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<ResetPasswordRepository>(
      () => ResetPasswordRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<ProfileRepository>(
        () => ProfileRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<TransactionRepository>(
      () => TransactionRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<PlaylistRepository>(
        () => PlaylistRepository(client: serviceLocator()),
  );

  serviceLocator.registerLazySingleton<CalorieCalculatorRepository>(
        () => CalorieCalculatorRepository(client: serviceLocator()),
  );


  // Blocs registration
  serviceLocator.registerFactory<AuthBloc>(
        () => AuthBloc(authRepository: serviceLocator<AuthRepository>()
        , userProfileRepository: serviceLocator<UserProfileRepository>(),
      resetPasswordRepository: serviceLocator<ResetPasswordRepository>())
  );

  serviceLocator.registerFactory<CourseBloc>(
        () => CourseBloc(courseRepository: serviceLocator<CourseRepository>()),
  );

  serviceLocator.registerFactory<CourseDetailBloc>(
        () => CourseDetailBloc(courseRepository: serviceLocator<CourseRepository>()),
  );

  serviceLocator.registerFactory<CategoryBloc>(
        () => CategoryBloc(courseRepository: serviceLocator<CourseRepository>()),
  );

  serviceLocator.registerFactory<ShopCategoryBloc>(
        () => ShopCategoryBloc(shopRepository: serviceLocator<ShopRepository>()),
  );

  serviceLocator.registerFactory<ShopItemBloc>(
        () => ShopItemBloc(shopRepository: serviceLocator<ShopRepository>()),
  );

  serviceLocator.registerFactory<ShopItemDetailBloc>(
        () => ShopItemDetailBloc(shopRepository: serviceLocator<ShopRepository>()),
  );

  serviceLocator.registerFactory<WishlistBloc>(
        () => WishlistBloc(shopRepository: serviceLocator<ShopRepository>()),
  );

  serviceLocator.registerFactory<CartBloc>(
        () => CartBloc(shopRepository: serviceLocator<ShopRepository>()),
  );

  serviceLocator.registerFactory<MealPlanBloc>(
        () => MealPlanBloc(mealPlanRepository: serviceLocator<MealPlanRepository>()),
  );

  serviceLocator.registerFactory<MealPlanDetailBloc>(
        () => MealPlanDetailBloc(mealPlanRepository: serviceLocator<MealPlanRepository>()),
  );

  serviceLocator.registerFactory<AudioBookBloc>(
        () => AudioBookBloc(repository: serviceLocator<AudioBookRepository>()),
  );

  // serviceLocator.registerFactory<TodoBloc>(
  //       () => TodoBloc(toDoRepository: serviceLocator<TodoRepository>()),
  // );
  serviceLocator.registerFactory<TodoBloc>(
        () => TodoBloc(), // TodoBloc constructor no longer takes TodoRepository
  );

  serviceLocator.registerFactory<PackagePlanBloc>(
      () => PackagePlanBloc(packageRepository: serviceLocator<PackageRepository>())
  );

  serviceLocator.registerFactory<PackageSubscriptionBloc>(
      () => PackageSubscriptionBloc(packageRepository: serviceLocator<PackageRepository>())
  );

  serviceLocator.registerFactory<PaymentMethodsBloc>(
      () => PaymentMethodsBloc(packageRepository: serviceLocator<PackageRepository>())
  );

  serviceLocator.registerFactory<SubscriptionBloc>(
      () => SubscriptionBloc(subscriptionRepository: serviceLocator<SubscriptionRepository>())
  );

  serviceLocator.registerFactory<ProfileBloc>(
      () => ProfileBloc(profileRepository: serviceLocator<ProfileRepository>())
  );

  serviceLocator.registerFactory<TransactionBloc>(
      () => TransactionBloc(transactionRepository: serviceLocator<TransactionRepository>(), userProfileRepository: serviceLocator<UserProfileRepository>())
  );

  serviceLocator.registerFactory<EcommercePaymentBloc>(
          () => EcommercePaymentBloc(transactionRepository: serviceLocator<TransactionRepository>())
  );

  serviceLocator.registerFactory<PlaylistBloc>(
          () => PlaylistBloc(playlistRepository: serviceLocator<PlaylistRepository>())
  );

  serviceLocator.registerFactory<CalorieCalculatorBloc>(
          () => CalorieCalculatorBloc(calorieCalculatorRepository: serviceLocator<CalorieCalculatorRepository>())
  );
}

