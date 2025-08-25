// lib/bloc/package_plan/package_plan_state.dart
part of 'package_plan_bloc.dart';

abstract class PackagePlanState extends Equatable {
  const PackagePlanState();

  @override
  List<Object> get props => [];
}

class PackagePlanInitial extends PackagePlanState {}

class PackagePlanLoading extends PackagePlanState {
  final String? loadingMessage; // Optional: for specific messages
  const PackagePlanLoading({this.loadingMessage});

  @override
  List<Object> get props => [loadingMessage ?? ''];
}

// State for when all package plans are loaded
class AllPackagePlansLoaded extends PackagePlanState {
  final List<PackagePlan> packages;
  final String? recommendedPackageId; // Optional

  const AllPackagePlansLoaded({required this.packages, this.recommendedPackageId});

  @override
  List<Object> get props => [packages, recommendedPackageId ?? ''];
}

// State for when a single package plan is loaded
class SinglePackagePlanLoaded extends PackagePlanState {
  final PackagePlan packagePlan;

  const SinglePackagePlanLoaded({required this.packagePlan});

  @override
  List<Object> get props => [packagePlan];
}

class PackagePlanError extends PackagePlanState {
  final String message;

  const PackagePlanError({required this.message});

  @override
  List<Object> get props => [message];
}
