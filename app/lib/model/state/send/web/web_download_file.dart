import 'package:dart_mappable/dart_mappable.dart';
import 'package:localsend_isolates/model/dto/file_dto.dart';

part 'web_download_file.mapper.dart';

@MappableClass()
class WebDownloadFile with WebDownloadFileMappable {
  final FileDto file;
  final Object? asset; // for thumbnails
  final String? path; // android, iOS, desktop
  final List<int>? bytes; // web

  const WebDownloadFile({
    required this.file,
    required this.asset,
    required this.path,
    required this.bytes,
  });
}
