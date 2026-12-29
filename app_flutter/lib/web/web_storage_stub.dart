import 'web_storage.dart';

WebSessionStorage createPlatformWebSessionStorage() =>
    InMemoryWebSessionStorage();
