import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/repositories/package_repository.dart';

part 'package_plan_event.dart';
part 'package_plan_state.dart';

class PackagePlanBloc extends Bloc<PackagePlanEvent, PackagePlanState> {
  final PackageRepository packageRepository;

  PackagePlanBloc({required this.packageRepository}) : super(PackagePlanInitial()) {
    on<FetchAllPackagePlans>(_onFetchAllPackagePlans);
    on<FetchSinglePackagePlan>(_onFetchSinglePackagePlan);
  }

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
        String? recommendedId;
        emit(AllPackagePlansLoaded(packages: packages, recommendedPackageId: recommendedId));
      },
    );
  }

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
