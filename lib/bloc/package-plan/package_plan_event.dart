// lib/bloc/package_plan/package_plan_event.dart
part of 'package_plan_bloc.dart';

abstract class PackagePlanEvent extends Equatable {
  const PackagePlanEvent();

  @override
  List<Object> get props => [];
}

// Event to fetch all package plans
class FetchAllPackagePlans extends PackagePlanEvent {}

// Event to fetch a single package plan by its ID
class FetchSinglePackagePlan extends PackagePlanEvent {
  final String packageId;

  const FetchSinglePackagePlan({required this.packageId});

  @override
  List<Object> get props => [packageId];
}
