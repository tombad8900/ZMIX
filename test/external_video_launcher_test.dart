import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zmix/external_video_launcher.dart';

const _externalVideoChannel =
    MethodChannel('app.zmix.zmix/external_video');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_externalVideoChannel, null);
  });

  test('sends the resolved stream URL to the external-player bridge', () async {
    const streamUrl = 'https://media.example/video.mp4';
    MethodCall? receivedCall;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_externalVideoChannel, (call) async {
      receivedCall = call;
      return true;
    });

    expect(await launchExternalVideo(streamUrl), isTrue);
    expect(receivedCall?.method, 'openVideo');
    expect(receivedCall?.arguments, {'url': streamUrl});
  });

  test('returns false when Android has no compatible video app', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_externalVideoChannel, (_) async => false);

    expect(
      await launchExternalVideo('https://media.example/video.mp4'),
      isFalse,
    );
  });

  test('returns false when the platform bridge is unavailable', () async {
    expect(await launchExternalVideo('https://media.example/video.mp4'), isFalse);
  });
}
