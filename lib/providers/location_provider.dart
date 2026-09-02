import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationProvider with ChangeNotifier {
  String currentAddress = "Fetching location...";
  Position? currentPosition;

  Future<Position?> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      currentAddress = "Location services disabled";
      notifyListeners();
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        currentAddress = "Permission denied";
        notifyListeners();
        return Future.error('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      currentAddress = "Permission denied permanently";
      notifyListeners();
      return Future.error('Location permissions are permanently denied.');
    }

    currentPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        
        // Prioritize specific street names, thoroughfares, or sub-localities
        String? street = place.street;
        String? thoroughfare = place.thoroughfare;
        String? subLocality = place.subLocality;
        String? locality = place.locality;
        String? adminArea = place.administrativeArea;

        // Construct the best possible granular address
        if (street != null && street.isNotEmpty) {
          currentAddress = street;
        } else if (thoroughfare != null && thoroughfare.isNotEmpty) {
          currentAddress = thoroughfare;
        } else if (subLocality != null && subLocality.isNotEmpty) {
          currentAddress = subLocality;
        } else if (locality != null && locality.isNotEmpty) {
          currentAddress = locality;
        } else {
          currentAddress = adminArea ?? "Unknown Location";
        }

        // Optional: append city/area if we grabbed a specific street
        if ((street != null || thoroughfare != null) && locality != null) {
          currentAddress = "$currentAddress, $locality";
        }
      }
    } catch (e) {
      currentAddress = "Ikorodu, Lagos"; // Clean default fallback
    }
    
    notifyListeners();
    return currentPosition;
  }
}