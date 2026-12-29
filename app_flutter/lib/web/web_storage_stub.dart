import 'web_storage.dart';

WebSessionStorage createPlatformWebSessionStorage() =>
    InMemoryWebSessionStorage();

Uri getPlatformDocumentBaseUri() => Uri.base;
