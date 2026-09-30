// ─── Content Repository (bundled) ─────────────────────────────────
import 'package:flutter/foundation.dart' show FlutterError;

import 'package:artistry360_stream/data/model/account_api_model.dart';
import 'package:artistry360_stream/data/model/legal_api_model.dart';
import 'package:artistry360_stream/data/repositories/content/content_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/legal_doc.dart';

/// The legal pages bundled in assets/demo/legal/ (exported from the website).
class ContentRepositoryLocal implements ContentRepository {
  @override
  Future<LegalDoc> legal(String slug) async {
    try {
      return legalDocFromJson(await loadDemoJson('legal/$slug') as Map<String, dynamic>);
    } on FlutterError {
      throw const NotFound("This page isn't available.");
    }
  }

  @override
  Future<List<FaqItem>> faq() async => [for (final j in await loadDemoJson('faq') as List) FaqApiModel.fromJson(j as Map<String, dynamic>).toEntity()];
}
