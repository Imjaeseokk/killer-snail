import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class StorageService {
  Future<String?> read();
  Future<void> write(String value);
}

class FileStorageService implements StorageService {
  FileStorageService({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;
  final Future<Directory> Function() _directory;
  Future<File> _file() async =>
      File('${(await _directory()).path}/snail-state-v1.json');

  @override
  Future<String?> read() async {
    final file = await _file();
    return await file.exists() ? await file.readAsString() : null;
  }

  @override
  Future<void> write(String value) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(value, flush: true);
    // Same-directory replacement; interrupted writes leave the last committed save intact.
    await temporary.rename(file.path);
  }
}
