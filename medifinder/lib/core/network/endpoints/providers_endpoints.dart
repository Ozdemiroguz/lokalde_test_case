abstract final class ProvidersEndpoints {
  const ProvidersEndpoints._();

  static const list = '/providers';

  static String detail(String id) => '$list/$id';

  static bool isDetailPath(String path) => path.startsWith('$list/');

  static String detailIdFromPath(String path) =>
      path.substring('$list/'.length);
}
