import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:reception_workforce_scheduler/core/firebase_target.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the device is, read once when asked. Never tracks in the background.
abstract class LocationSource {
  /// True when the app may read the position (asks the OS/browser if it has
  /// not been answered yet and [ask] is true).
  Future<bool> allowed({bool ask = false});

  /// One reading, or null when refused, off or too slow.
  Future<LocationFix?> current();
}

class GeolocatorSource implements LocationSource {
  @override
  Future<bool> allowed({bool ask = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied && ask) {
        p = await Geolocator.requestPermission();
      }
      return p == LocationPermission.always ||
          p == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<LocationFix?> current() async {
    try {
      if (!await allowed()) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return LocationFix(
          lat: p.latitude, lng: p.longitude, accuracyM: p.accuracy);
    } catch (_) {
      return null;
    }
  }
}

/// Test builds only (`USE_EMULATOR=true`): a position saved under
/// [key] as "lat,lng,accuracy" replaces the real one, so the presence flow
/// can be tried in a browser that cannot fake GPS.
class FakeLocationSource implements LocationSource {
  FakeLocationSource(this.real);
  final LocationSource real;
  static const key = 'e2e_fake_location';

  Future<LocationFix?> _fake() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    final parts = raw?.split(',').map(double.tryParse).toList();
    if (parts == null || parts.length != 3 || parts.contains(null)) return null;
    return LocationFix(lat: parts[0]!, lng: parts[1]!, accuracyM: parts[2]!);
  }

  @override
  Future<bool> allowed({bool ask = false}) async =>
      await _fake() != null || await real.allowed(ask: ask);

  @override
  Future<LocationFix?> current() async => await _fake() ?? await real.current();
}

final locationSourceProvider = Provider<LocationSource>((ref) =>
    useFirebaseEmulator
        ? FakeLocationSource(GeolocatorSource())
        : GeolocatorSource());
