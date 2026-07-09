import 'package:appare/build_config_utils/api_list.dart';
import 'package:appare/categories/entity/catalog_entity.dart';
import 'package:appare/network_utils/generic_repository.dart';

/// Data source for static/help content and cross-inventory search:
/// About Us, Help/FAQ, Contact Us and whole search.
class CatalogRepository {
  final GenericRepository _genericRepository = GenericRepository();

  Future<String?> aboutUs() async {
    final response = await _genericRepository.getData(
      ApiList.aboutUs,
      fromJson: GenericRepository.asMap,
    );
    final first = response.firstOrNull;
    if (first == null) return null;
    return (first['aboutus_content'] ??
            first['about_us'] ??
            first['content'])
        ?.toString();
  }

  Future<List<HelpEntity>> helpList() async {
    final response = await _genericRepository.getData(
      ApiList.helpList,
      fromJson: (json) => HelpEntity.fromJson(json),
    );
    return response.successData;
  }

  Future<void> contactUs(String userId, String message) async {
    await _genericRepository.postForm(
      ApiList.contactUs,
      {'user_id': userId, 'message': message},
      fromJson: GenericRepository.asMap,
    );
  }

  /// GET /api/mobsearch?user_id=...&item_name=...&keyword=...
  Future<List<SearchEntity>> search(
      String userId, String query, String keyword) async {
    final response = await _genericRepository.getData(
      "${ApiList.wholeSearch}?user_id=$userId"
      "&item_name=${Uri.encodeQueryComponent(query)}&keyword=$keyword",
      fromJson: (json) => SearchEntity.fromJson(json),
    );
    return response.successData;
  }
}
