abstract final class Endpoints {
  static const baseUrl = 'https://dummyjson.com';
  static const products = '/products';
  static const search = '/products/search';
  static const categories = '/products/categories';

  static String category(String slug) => '/products/category/$slug';
}
