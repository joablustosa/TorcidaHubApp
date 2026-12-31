import '../config/api_config.dart';
import '../utils/marketplace_format.dart';

class VenueListItem {
  final int id;
  final String slug;
  final String name;
  final String photo;
  final String location;
  final String city;
  final String neighborhood;
  final String uf;
  final int? capacity;
  final double? price;
  final String category;
  final String whatsapp;
  final bool sponsored;
  final double? rating;
  final int reviewCount;

  const VenueListItem({
    required this.id,
    required this.slug,
    required this.name,
    required this.photo,
    required this.location,
    required this.city,
    required this.neighborhood,
    required this.uf,
    required this.capacity,
    required this.price,
    required this.category,
    required this.whatsapp,
    required this.sponsored,
    required this.rating,
    required this.reviewCount,
  });

  factory VenueListItem.fromJson(Map<String, dynamic> json) {
    final images = asStringList(json['images']);
    final photo = resolveMediaUrl(
      asString(json['cover_image']).isNotEmpty
          ? asString(json['cover_image'])
          : asString(json['photo']).isNotEmpty
              ? asString(json['photo'])
              : (images.isNotEmpty ? images.first : ''),
      ApiConfig.baseUrl,
    );
    final price = asDouble(json['min_package_price']) ??
        asDouble(json['price_from']) ??
        asDouble(json['price']);
    return VenueListItem(
      id: asInt(json['id']) ?? 0,
      slug: asString(json['slug']),
      name: asString(
        json['display_name'],
        asString(json['name'], asString(json['enterprise_name'], 'Casa de festas')),
      ),
      photo: photo,
      location: locationLine(
        neighborhood: asString(json['neighborhood']),
        city: asString(json['city']),
        location: asString(json['location']),
        uf: asString(json['uf']),
      ),
      city: asString(json['city']),
      neighborhood: asString(json['neighborhood']),
      uf: asString(json['uf']),
      capacity: asInt(json['capacity']),
      price: price,
      category: asString(json['category'], asString(json['segment'])),
      whatsapp: asString(json['contact_whatsapp'], asString(json['whatsapp'])),
      sponsored: asInt(json['is_sponsored']) == 1,
      rating: asDouble(json['average_rating']),
      reviewCount: asInt(json['review_count']) ?? 0,
    );
  }
}

class VenuePackage {
  final int id;
  final String name;
  final String description;
  final double? price;
  final int? duration;
  final List<String> includes;

  const VenuePackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.includes,
  });

  factory VenuePackage.fromJson(Map<String, dynamic> json) {
    return VenuePackage(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name'], 'Pacote'),
      description: asString(json['description']),
      price: asDouble(json['price']),
      duration: asInt(json['duration']),
      includes: asStringList(json['includes']),
    );
  }
}

class VenueDetail {
  final VenueListItem item;
  final String description;
  final String address;
  final List<String> images;
  final List<String> amenities;
  final List<VenuePackage> packages;
  final String phone;
  final String instagram;

  const VenueDetail({
    required this.item,
    required this.description,
    required this.address,
    required this.images,
    required this.amenities,
    required this.packages,
    required this.phone,
    required this.instagram,
  });

  factory VenueDetail.fromJson(Map<String, dynamic> json) {
    final item = VenueListItem.fromJson(json);
    final images = <String>{
      if (item.photo.isNotEmpty) item.photo,
      ...asStringList(json['images']).map(
        (url) => resolveMediaUrl(url, ApiConfig.baseUrl),
      ),
    }.where((url) => url.isNotEmpty).toList();
    final packages = (json['packages'] is List)
        ? (json['packages'] as List)
            .whereType<Map>()
            .map((row) => VenuePackage.fromJson(Map<String, dynamic>.from(row)))
            .toList()
        : <VenuePackage>[];
    return VenueDetail(
      item: item,
      description: asString(json['description']),
      address: asString(json['address']),
      images: images,
      amenities: asStringList(json['amenities']),
      packages: packages,
      phone: asString(json['contact_phone'], asString(json['phone'])),
      instagram: asString(json['contact_instagram']),
    );
  }

  factory VenueDetail.fromListItem(VenueListItem item) {
    return VenueDetail(
      item: item,
      description: '',
      address: item.location,
      images: item.photo.isEmpty ? const [] : [item.photo],
      amenities: const [],
      packages: const [],
      phone: '',
      instagram: '',
    );
  }
}

class VenuePage {
  final List<VenueListItem> items;
  final int total;
  final int page;
  final int size;

  const VenuePage({
    required this.items,
    required this.total,
    required this.page,
    required this.size,
  });
}

class VenueFilters {
  final List<String> cities;
  final List<String> neighborhoods;
  final Map<String, List<String>> neighborhoodsByCity;
  final List<String> categories;

  const VenueFilters({
    required this.cities,
    required this.neighborhoods,
    required this.neighborhoodsByCity,
    required this.categories,
  });

  factory VenueFilters.fromJson(Map<String, dynamic> json) {
    final byCity = <String, List<String>>{};
    final raw = json['neighborhoods_by_city'];
    if (raw is Map) {
      raw.forEach((key, value) {
        byCity[key.toString()] = asStringList(value);
      });
    }
    return VenueFilters(
      cities: asStringList(json['cities']),
      neighborhoods: asStringList(json['neighborhoods']),
      neighborhoodsByCity: byCity,
      categories: asStringList(json['categories']),
    );
  }
}

class OfferItem {
  final int id;
  final String kind;
  final String kindName;
  final String title;
  final String description;
  final String category;
  final String categoryName;
  final double? price;
  final String priceUnit;
  final String city;
  final String neighborhood;
  final String location;
  final String photo;
  final String whatsapp;
  final String sellerName;
  final int? listingId;
  final bool sponsored;
  final int published;

  const OfferItem({
    required this.id,
    required this.kind,
    required this.kindName,
    required this.title,
    required this.description,
    required this.category,
    required this.categoryName,
    required this.price,
    required this.priceUnit,
    required this.city,
    required this.neighborhood,
    required this.location,
    required this.photo,
    required this.whatsapp,
    required this.sellerName,
    required this.listingId,
    required this.sponsored,
    required this.published,
  });

  factory OfferItem.fromJson(Map<String, dynamic> json) {
    return OfferItem(
      id: asInt(json['id']) ?? 0,
      kind: asString(json['kind']),
      kindName: asString(
        json['kind_name'],
        asString(json['kind']) == 'product' ? 'Produto' : 'Serviço',
      ),
      title: asString(json['title'], 'Oferta'),
      description: asString(json['description']),
      category: asString(json['category']),
      categoryName: asString(json['category_name'], asString(json['category'])),
      price: asDouble(json['price']),
      priceUnit: asString(json['price_unit']),
      city: asString(json['city']),
      neighborhood: asString(json['neighborhood']),
      location: locationLine(
        neighborhood: asString(json['neighborhood']),
        city: asString(json['city']),
        location: asString(json['location']),
      ),
      photo: resolveMediaUrl(asString(json['photo']), ApiConfig.baseUrl),
      whatsapp: asString(json['whatsapp']),
      sellerName: asString(json['seller_name'], 'Empresa'),
      listingId: asInt(json['listing_id']),
      sponsored: asInt(json['is_sponsored']) == 1,
      published: asInt(json['published']) ?? 1,
    );
  }
}

class OfferPage {
  final List<OfferItem> items;
  final int total;
  final int page;
  final int size;

  const OfferPage({
    required this.items,
    required this.total,
    required this.page,
    required this.size,
  });
}

class OfferCategory {
  final String key;
  final String name;
  final String defaultKind;

  const OfferCategory({
    required this.key,
    required this.name,
    required this.defaultKind,
  });

  factory OfferCategory.fromJson(Map<String, dynamic> json) {
    return OfferCategory(
      key: asString(json['key']),
      name: asString(json['name'], asString(json['key'])),
      defaultKind: asString(json['default_kind']),
    );
  }
}

class OfferCatalog {
  final List<OfferCategory> categories;

  const OfferCatalog({required this.categories});

  factory OfferCatalog.fromJson(Map<String, dynamic> json) {
    final rows = json['categories'];
    return OfferCatalog(
      categories: rows is List
          ? rows
              .whereType<Map>()
              .map((row) =>
                  OfferCategory.fromJson(Map<String, dynamic>.from(row)))
              .toList()
          : const [],
    );
  }
}

class PortalAd {
  final int id;
  final String title;
  final String image;
  final String link;
  final int? listingId;
  final String location;

  const PortalAd({
    required this.id,
    required this.title,
    required this.image,
    required this.link,
    required this.listingId,
    required this.location,
  });

  factory PortalAd.fromJson(Map<String, dynamic> json) {
    return PortalAd(
      id: asInt(json['id']) ?? 0,
      title: asString(json['title'], asString(json['listing_name'], 'Patrocinado')),
      image: resolveMediaUrl(asString(json['image']), ApiConfig.baseUrl),
      link: asString(json['link']),
      listingId: asInt(json['listing_id']),
      location: asString(json['location']),
    );
  }
}
