import 'package:flutter/services.dart';

const _externalVideoChannel =
    MethodChannel('app.zmix.zmix/external_video');

/// Opens a resolved video URL with the Android system video app chooser.
/// Returns false when no compatible external player is available.
Future<bool> launchExternalVideo(String videoUrl) async {
  try {
    return await _externalVideoChannel.invokeMethod<bool>(
          'openVideo',
          {'url': videoUrl},
        ) ??
        false;
  } on MissingPluginException {
    return false;
  }
}
