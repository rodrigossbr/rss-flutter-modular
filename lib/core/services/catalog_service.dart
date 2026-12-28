import '../models/catalog_item.dart';

/// Root-owned catalog service registered in [coreModule].
class CatalogService {
  List<CatalogItem> get allItems => sampleCatalogItems;

  CatalogItem? findById(String id) {
    for (final item in sampleCatalogItems) {
      if (item.id == id) return item;
    }
    return null;
  }
}
