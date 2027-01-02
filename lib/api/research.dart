import 'package:flutter/foundation.dart';

import 'api_client.dart';

// The conference's accepted papers (/api/research/library) and the guest's own
// certificates for theirs (/api/certificates/me). The guest only reads them.

@immutable
class ResearchPaper {
  const ResearchPaper({
    required this.id,
    required this.title,
    this.researcher = '',
    this.hasFile = false,
  });

  factory ResearchPaper.fromJson(Map<String, dynamic> j) {
    String text(Object? v) => v is String ? v.trim() : '';
    return ResearchPaper(
      id: (j['id'] as num).toInt(),
      title: text(j['title']),
      researcher: text(j['researcherName']),
      hasFile: text(j['downloadUrl']).isNotEmpty,
    );
  }

  final int id;

  /// As staff wrote it, in any language.
  final String title;
  final String researcher;

  /// A paper may be listed before its file is uploaded.
  final bool hasFile;

  bool matches(String query) {
    final q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        researcher.toLowerCase().contains(q);
  }
}

abstract class ResearchService {
  /// Tests put a fake here.
  static ResearchService instance = ApiResearchService();

  /// The accepted papers.
  Future<List<ResearchPaper>> library();

  /// The guest's own papers that have a certificate.
  Future<List<ResearchPaper>> certificates();

  /// The paper itself: a PDF or a picture.
  Future<Uint8List> paperFile(int id);

  /// The certificate of the guest's paper [id].
  Future<Uint8List> certificateFile(int id);
}

class ApiResearchService implements ResearchService {
  static Future<List<ResearchPaper>> _list(String path) async => [
    for (final j in await ApiClient.getList(path))
      if (j['id'] is num) ResearchPaper.fromJson(j),
  ];

  @override
  Future<List<ResearchPaper>> library() => _list('/api/research/library');

  @override
  Future<List<ResearchPaper>> certificates() => _list('/api/certificates/me');

  @override
  Future<Uint8List> paperFile(int id) =>
      ApiClient.getBytes('/api/research/$id/file');

  @override
  Future<Uint8List> certificateFile(int id) =>
      ApiClient.getBytes('/api/research/$id/certificate');
}
