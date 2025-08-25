// lib/bloc/package_plan/package_plan_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart'; // Import dartz for Either
import 'package:equatable/equatable.dart';
import 'package:yerase/core/exceptions/failure.dart'; // Import Failure
// Ensure this path is correct for your PackagePlan model
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/repositories/package_repository.dart';

import '../../data/package_plan_model.dart';

part 'package_plan_event.dart';
part 'package_plan_state.dart';

class PackagePlanBloc extends Bloc<PackagePlanEvent, PackagePlanState> {
  final PackageRepository packageRepository;

  PackagePlanBloc({required this.packageRepository}) : super(PackagePlanInitial()) {
    // Register event handlers
    on<FetchAllPackagePlans>(_onFetchAllPackagePlans);
    on<FetchSinglePackagePlan>(_onFetchSinglePackagePlan);
  }

  // Handler for FetchAllPackagePlans event
  Future<void> _onFetchAllPackagePlans(
      FetchAllPackagePlans event,
      Emitter<PackagePlanState> emit,
      ) async {
    emit(const PackagePlanLoading(loadingMessage: 'Loading packages...'));
    final Either<Failure, List<PackagePlan>> failureOrPackages =
    await packageRepository.fetchAllPackagePlans();

    failureOrPackages.fold(
          (failure) => emit(PackagePlanError(message: failure.reason)),
          (packages) {
        // Optional: Determine a recommended package if your API/logic supports it
        String? recommendedId;
        // Example: if your PackagePlan model has an 'isRecommended' field
        // if (packages.isNotEmpty) {
        //   try {
        //      final recommended = packages.firstWhere((p) => p.isRecommended);
        //      recommendedId = recommended.id;
        //   } catch (e) {
        //     // No recommended package found, or take the first one
        //     // recommendedId = packages.first.id;
        //   }
        // }
        emit(AllPackagePlansLoaded(packages: packages, recommendedPackageId: recommendedId));
      },
    );
  }

  // Handler for FetchSinglePackagePlan event
  Future<void> _onFetchSinglePackagePlan(
      FetchSinglePackagePlan event,
      Emitter<PackagePlanState> emit,
      ) async {
    emit(PackagePlanLoading(loadingMessage: 'Loading details for package ${event.packageId}...'));
    final Either<Failure, PackagePlan> failureOrPackage =
    await packageRepository.fetchPackagePlanById(event.packageId);

    failureOrPackage.fold(
          (failure) => emit(PackagePlanError(message: failure.reason)),
          (packagePlan) => emit(SinglePackagePlanLoaded(packagePlan: packagePlan)),
    );
  }
}
