import 'package:tulip/controller/categories_state.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final MockCatalogRepository repository;

  CategoriesCubit({required this.repository}) : super(const CategoriesState());

  Future<void> loadFirstPage() async {
    emit(state.copyWith(status: CategoriesStatus.loading, pageNumber: 1));
    try {
      final data = await repository.getCategories(pageNumber: 1);
      emit(
        state.copyWith(
          status: CategoriesStatus.success,
          categories: data.items,
          pageNumber: data.pageNumber,
          hasNextPage: data.hasNextPage,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CategoriesStatus.failure,
          loadingMore: false,
          errorMessage: 'unable_to_load_categories',
        ),
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.loadingMore || !state.hasNextPage) return;

    emit(state.copyWith(loadingMore: true));
    try {
      final data = await repository.getCategories(
        pageNumber: state.pageNumber + 1,
      );
      emit(
        state.copyWith(
          status: CategoriesStatus.success,
          categories: [...state.categories, ...data.items],
          pageNumber: data.pageNumber,
          hasNextPage: data.hasNextPage,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'unable_to_load_categories',
        ),
      );
    }
  }
}
