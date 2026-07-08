import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/categories/entity/catalog_entity.dart';
import 'package:appare/categories/repository/catalog_repository.dart';
import 'package:appare/network_utils/generic_view_model.dart';

/// View-model for static/help content and cross-inventory search
/// (About Us, Help/FAQ, Contact Us, whole search). Delegates data access to
/// [CatalogRepository]; the views own their own UI state.
class CatalogViewModel extends GenericViewModel {
  final CatalogRepository _repo;
  CatalogViewModel({CatalogRepository? repository})
      : _repo = repository ?? CatalogRepository();

  Future<String?> aboutUs() => _repo.aboutUs();

  Future<List<HelpEntity>> helpList() => _repo.helpList();

  Future<void> contactUs(String message) =>
      _repo.contactUs(UserDetails.userId, message);

  Future<List<SearchEntity>> search(String query, String keyword) =>
      _repo.search(UserDetails.userId, query, keyword);
}
