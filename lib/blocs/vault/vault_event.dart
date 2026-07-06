import 'package:equatable/equatable.dart';

abstract class VaultEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchDashboardData extends VaultEvent {
  final String? search;
  FetchDashboardData({this.search});
  @override
  List<Object?> get props => [search];
}

class StoreItemRequested extends VaultEvent {
  final String name;
  final String? imagePath;
  final List<Map<String, String>> accounts;
  StoreItemRequested({required this.name, this.imagePath, required this.accounts});
  @override
  List<Object?> get props => [name, imagePath, accounts];
}

class FetchItemDetail extends VaultEvent {
  final int categoryId;
  final String? search;
  FetchItemDetail({required this.categoryId, this.search});
  @override
  List<Object?> get props => [categoryId, search];
}

class AddAccountRequested extends VaultEvent {
  final int categoryId;
  final String email;
  final String password;
  final String? description;
  AddAccountRequested({required this.categoryId, required this.email, required this.password, this.description});
  @override
  List<Object?> get props => [categoryId, email, password, description];
}

class UpdateAccountRequested extends VaultEvent {
  final int accountId;
  final int categoryId;
  final String email;
  final String password;
  final String description;
  UpdateAccountRequested({required this.accountId, required this.categoryId, required this.email, required this.password, required this.description});
  @override
  List<Object?> get props => [accountId, categoryId, email, password, description];
}

class DeleteAccountRequested extends VaultEvent {
  final int accountId;
  final int categoryId;
  DeleteAccountRequested({required this.accountId, required this.categoryId});
  @override
  List<Object?> get props => [accountId, categoryId];
}