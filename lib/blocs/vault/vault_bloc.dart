import 'package:flutter_bloc/flutter_bloc.dart';
import 'vault_event.dart';
import 'vault_state.dart';
import 'package:flutter_application_akhir/services/api_service.dart';

class VaultBloc extends Bloc<VaultEvent, VaultState> {
  VaultBloc() : super(VaultInitial()) {

    // READ Dashboard
    on<FetchDashboardData>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.getDashboard(search: event.search);
        if (response['status'] == 'success') {
          emit(VaultDashboardLoaded(categories: response['data'] ?? []));
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal memuat dashboard.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal memuat data dashboard.'));
      }
    });

    // CREATE Item
    on<StoreItemRequested>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.storeItem(
          name: event.name,
          imagePath: event.imagePath,
          accounts: event.accounts,
        );
        if (response['status'] == 'success') {
          emit(VaultActionSuccess(message: response['message'] ?? 'Berhasil disimpan!'));
          add(FetchDashboardData());
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal menyimpan.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal menyimpan aplikasi baru.'));
      }
    });

    // READ Detail
    on<FetchItemDetail>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.getItemDetail(event.categoryId, search: event.search);
        if (response['status'] == 'success') {
          emit(VaultDetailLoaded(
            categoryId: event.categoryId,
            categoryName: response['data']['name'] ?? '',
            accounts: response['data']['accounts'] ?? [],
          ));
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal memuat detail.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal memuat detail akun.'));
      }
    });

    // CREATE Akun tambahan di detail
    on<AddAccountRequested>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.addMoreAccount(
          categoryId: event.categoryId,
          email: event.email,
          password: event.password,
          description: event.description,
        );
        if (response['status'] == 'success') {
          emit(VaultActionSuccess(message: 'Akun berhasil ditambahkan.'));
          add(FetchItemDetail(categoryId: event.categoryId));
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal menambah.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal menambah akun.'));
      }
    });

    // UPDATE Akun
    on<UpdateAccountRequested>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.updateAccount(
          id: event.accountId,
          email: event.email,
          password: event.password,
          description: event.description,
        );
        if (response['status'] == 'success') {
          emit(VaultActionSuccess(message: 'Akun berhasil diperbarui.'));
          add(FetchItemDetail(categoryId: event.categoryId));
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal update.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal update akun.'));
      }
    });

    // DELETE Akun
    on<DeleteAccountRequested>((event, emit) async {
      emit(VaultLoading());
      try {
        final response = await ApiService.deleteAccount(event.accountId);
        if (response['status'] == 'success') {
          emit(VaultActionSuccess(message: 'Akun berhasil dihapus.'));
          add(FetchItemDetail(categoryId: event.categoryId));
        } else {
          emit(VaultFailure(error: response['message'] ?? 'Gagal hapus.'));
        }
      } catch (e) {
        emit(VaultFailure(error: 'Gagal menghapus akun.'));
      }
    });
  }
}