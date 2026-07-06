import 'package:equatable/equatable.dart';

abstract class VaultState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VaultInitial extends VaultState {}
class VaultLoading extends VaultState {}

class VaultDashboardLoaded extends VaultState {
  final List<dynamic> categories;
  VaultDashboardLoaded({required this.categories});
  @override
  List<Object?> get props => [categories];
}

class VaultDetailLoaded extends VaultState {
  final int categoryId;
  final String categoryName;
  final List<dynamic> accounts;
  VaultDetailLoaded({required this.categoryId, required this.categoryName, required this.accounts});
  @override
  List<Object?> get props => [categoryId, categoryName, accounts];
}

class VaultActionSuccess extends VaultState {
  final String message;
  VaultActionSuccess({required this.message});
  @override
  List<Object?> get props => [message];
}

class VaultFailure extends VaultState {
  final String error;
  VaultFailure({required this.error});
  @override
  List<Object?> get props => [error];
}