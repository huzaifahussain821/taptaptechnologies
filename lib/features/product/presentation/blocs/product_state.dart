part of 'product_cubit.dart';

enum ProductStatus { initial, loading, success, failure }

class ProductState extends Equatable {
  final ProductStatus status;
  final List<ProductModel> allProducts;
  final List<ProductModel> filteredProducts;
  final String searchQuery;
  final String selectedCategory;
  final bool inStockOnly;
  final String? errorMessage;

  const ProductState({
    required this.status,
    required this.allProducts,
    required this.filteredProducts,
    required this.searchQuery,
    required this.selectedCategory,
    required this.inStockOnly,
    this.errorMessage,
  });

  const ProductState.initial()
      : status = ProductStatus.initial,
        allProducts = const [],
        filteredProducts = const [],
        searchQuery = '',
        selectedCategory = 'All',
        inStockOnly = false,
        errorMessage = null;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? allProducts,
    List<ProductModel>? filteredProducts,
    String? searchQuery,
    String? selectedCategory,
    bool? inStockOnly,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allProducts,
    filteredProducts,
    searchQuery,
    selectedCategory,
    inStockOnly,
    errorMessage,
  ];
}
