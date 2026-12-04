// دسترسی به StorageService از طریق Riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

/// در main با مقدار واقعی جایگزین می‌شود
final Provider<StorageService> storageServiceProvider =
    Provider<StorageService>(
  (ref) => throw UnimplementedError(
    'storageServiceProvider باید در ProviderScope جایگزین شود',
  ),
);
