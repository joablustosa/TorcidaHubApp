import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/marketplace_models.dart';

class PublicApiException implements Exception {
  final String message;
  PublicApiException(this.message);

  @override
  String toString() => message;
}

class PublicApiService {
  static final PublicApiService _instance = PublicApiService._();
  factory PublicApiService() => _instance;
  PublicApiService._();

  static const String _prefix = '/api/FestaPublic/v1';

  Uri _uri(String path, [Map<String, String>? query]) {
    final filtered = <String, String>{};
    query?.forEach((key, value) {
      if (value.trim().isNotEmpty) filtered[key] = value.trim();
    });
    return Uri.parse('${ApiConfig.baseUrl}$_prefix$path').replace(
      queryParameters: filtered.isEmpty ? null : filtered,
    );
  }

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    try {
      final response = await http
          .get(
            _uri(path, query),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 404) {
        throw PublicApiException('Conteúdo não encontrado.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw PublicApiException(
          'Não foi possível carregar os dados (${response.statusCode}).',
        );
      }
      if (response.bodyBytes.isEmpty) return null;
      return json.decode(utf8.decode(response.bodyBytes));
    } on PublicApiException {
      rethrow;
    } catch (_) {
      throw PublicApiException(
        'Não foi possível conectar. Verifique a internet e tente novamente.',
      );
    }
  }

  List<Map<String, dynamic>> _asMapList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    if (data is Map && data['items'] is List) {
      return (data['items'] as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    return const [];
  }

  Future<List<VenueListItem>> featuredVenues({int limit = 8}) async {
    final data = await _get('/venues/featured', {'limit': '$limit'});
    return _asMapList(data).map(VenueListItem.fromJson).toList();
  }

  Future<VenuePage> searchVenues({
    String q = '',
    String city = '',
    String category = '',
    String neighborhood = '',
    int page = 1,
    int size = 20,
  }) async {
    final data = await _get('/venues/search', {
      'q': q,
      'city': city,
      'category': category,
      'neighborhood': neighborhood,
      'page': '$page',
      'size': '$size',
    });
    final items = _asMapList(data).map(VenueListItem.fromJson).toList();
    if (data is Map) {
      return VenuePage(
        items: items,
        total: data['total'] is num ? (data['total'] as num).toInt() : items.length,
        page: data['page'] is num ? (data['page'] as num).toInt() : page,
        size: data['size'] is num ? (data['size'] as num).toInt() : size,
      );
    }
    return VenuePage(items: items, total: items.length, page: page, size: size);
  }

  Future<VenueFilters> venueFilters() async {
    final data = await _get('/venues/filters');
    if (data is Map) {
      return VenueFilters.fromJson(Map<String, dynamic>.from(data));
    }
    return const VenueFilters(
      cities: [],
      neighborhoods: [],
      neighborhoodsByCity: {},
      categories: [],
    );
  }

  Future<VenueDetail> venueDetail(int id, {VenueListItem? fallback}) async {
    try {
      final data = await _get('/venues/$id');
      if (data is Map) {
        return VenueDetail.fromJson(Map<String, dynamic>.from(data));
      }
    } catch (_) {
      if (fallback != null) return VenueDetail.fromListItem(fallback);
      rethrow;
    }
    if (fallback != null) return VenueDetail.fromListItem(fallback);
    throw PublicApiException('Casa de festas não encontrada.');
  }

  Future<OfferCatalog> offerCatalog() async {
    final data = await _get('/offers/catalog');
    if (data is Map) {
      return OfferCatalog.fromJson(Map<String, dynamic>.from(data));
    }
    return const OfferCatalog(categories: []);
  }

  Future<List<OfferItem>> featuredOffers({
    required String kind,
    int limit = 8,
  }) async {
    final data = await _get('/offers/featured', {
      'kind': kind,
      'limit': '$limit',
    });
    return _asMapList(data).map(OfferItem.fromJson).toList();
  }

  Future<OfferPage> searchOffers({
    String q = '',
    String kind = '',
    String category = '',
    String city = '',
    String neighborhood = '',
    int page = 1,
    int size = 20,
  }) async {
    final data = await _get('/offers', {
      'q': q,
      'kind': kind,
      'category': category,
      'city': city,
      'neighborhood': neighborhood,
      'page': '$page',
      'size': '$size',
    });
    final items = _asMapList(data).map(OfferItem.fromJson).toList();
    if (data is Map) {
      return OfferPage(
        items: items,
        total: data['total'] is num ? (data['total'] as num).toInt() : items.length,
        page: data['page'] is num ? (data['page'] as num).toInt() : page,
        size: data['size'] is num ? (data['size'] as num).toInt() : size,
      );
    }
    return OfferPage(items: items, total: items.length, page: page, size: size);
  }

  Future<OfferItem> offerDetail(int id) async {
    final data = await _get('/offers/$id');
    if (data is Map) {
      return OfferItem.fromJson(Map<String, dynamic>.from(data));
    }
    throw PublicApiException('Oferta não encontrada.');
  }

  Future<List<PortalAd>> ads({required String placement}) async {
    try {
      final data = await _get('/ads', {'placement': placement});
      return _asMapList(data).map(PortalAd.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }
}
