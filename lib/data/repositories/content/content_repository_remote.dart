// ─── Content Repository (API) ─────────────────────────────────────
import 'package:artistry360_stream/data/model/account_api_model.dart';
import 'package:artistry360_stream/data/model/legal_api_model.dart';
import 'package:artistry360_stream/data/repositories/content/content_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/legal_doc.dart';

/// `GET content/legal/:doc`, falling back to the copy bundled with the app
/// when offline: the terms must always open, even with no connection.
class ContentRepositoryRemote implements ContentRepository {
  ContentRepositoryRemote(this._api);
  final ApiClient _api;

  @override
  Future<LegalDoc> legal(String slug) async {
    try {
      return await guard(() async => legalDocFromJson(await _api.get<Map<String, dynamic>>('/content/legal/${Uri.encodeComponent(slug)}')));
    } on Offline {
      return legalDocFromJson(await loadDemoJson('legal/$slug') as Map<String, dynamic>);
    }
  }

  /// `GET content/faq`, or the bundled answers when offline.
  @override
  Future<List<FaqItem>> faq() async {
    List<FaqItem> parse(dynamic json) => [for (final j in json as List) FaqApiModel.fromJson(j as Map<String, dynamic>).toEntity()];
    try {
      return await guard(() async => parse(await _api.get<List<dynamic>>('/content/faq')));
    } on Offline {
      return parse(await loadDemoJson('faq'));
    }
  }
}
