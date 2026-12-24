import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/core/sharing/gen/shared_text_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/app/src/main/kotlin/com/maniak/fresh_list/SharedTextApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.maniak.fresh_list',
      useJni: true,
    ),
  ),
)
@HostApi()
abstract class SharedTextHostApi {
  String? getInitialSharedText();
}

@FlutterApi()
abstract class SharedTextFlutterApi {
  void onSharedText(String text);
}
