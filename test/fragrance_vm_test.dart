import 'package:flutter_test/flutter_test.dart';
import '../lib/models.dart';
import '../lib/services/fragrance_api_service.dart';
import '../lib/viewmodels/fragrance_vm.dart';

class _FakeFragranceApiService implements FragranceApiService {
  final fragrance = const Fragrance(name: 'Test scent', slug: 'test-scent');
  String? searchedQuery;
  String? loadedSlug;

  @override
  Future<List<Fragrance>> searchFragrances(String query) async {
    searchedQuery = query;
    return [fragrance];
  }

  @override
  Future<List<Fragrance>> getSimilarFragrances(String slug) async {
    return [];
  }

  @override
  Future<Fragrance> getFragranceBySlug(String slug) async {
    loadedSlug = slug;
    return fragrance;
  }
}

// Unit tests for FragranceViewModel
void main() {
  test('delegates searches to the injected API service', () async {
    final service = _FakeFragranceApiService();
    final viewModel = FragranceViewModel(service);
    addTearDown(viewModel.dispose);

    await viewModel.searchFragrances('amber');

    expect(service.searchedQuery, 'amber');
    expect(viewModel.fragrances, [service.fragrance]);
  });

  test('delegates fragrance loading to the injected API service', () async {
    final service = _FakeFragranceApiService();
    final viewModel = FragranceViewModel(service);
    addTearDown(viewModel.dispose);

    await viewModel.loadFragrance('test-scent');

    expect(service.loadedSlug, 'test-scent');
    expect(viewModel.selectedFragrance, service.fragrance);
  });
}
