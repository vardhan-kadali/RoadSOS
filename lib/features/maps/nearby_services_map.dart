import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../services/location_service.dart';

class POI {
  final String name;
  final double latitude;
  final double longitude;
  final String type; // hospital, clinic, pharmacy
  final String? address;

  POI({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.type,
    this.address,
  });

  factory POI.fromJson(Map<String, dynamic> json, String type) {
    return POI(
      name: json['tags']?['name'] ?? 'Unknown',
      latitude: json['lat']?.toDouble() ?? 0.0,
      longitude: json['lon']?.toDouble() ?? 0.0,
      type: type,
      address: json['tags']?['addr:full'] ?? json['tags']?['contact:email'],
    );
  }
}

class NearbyServicesMap extends StatefulWidget {
  const NearbyServicesMap({super.key});

  @override
  State<NearbyServicesMap> createState() => _NearbyServicesMapState();
}

class _NearbyServicesMapState extends State<NearbyServicesMap> {
  Position? position;
  late MapController mapController;
  bool isLoading = true;
  List<POI> nearbyPOIs = [];

  @override
  void initState() {
    super.initState();
    mapController = MapController();
    getLocation();
  }

  Future<void> getLocation() async {
    try {
      Position pos = await LocationService.getCurrentLocation();

      if (mounted) {
        setState(() {
          position = pos;
          isLoading = false;
        });

        // Center map on user location after a brief delay
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          mapController.move(
            LatLng(pos.latitude, pos.longitude),
            15.0,
          );
        }

        // Fetch nearby POIs
        await fetchNearbyPOIs(pos.latitude, pos.longitude);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> fetchNearbyPOIs(double lat, double lon) async {
    try {
      const radius = 2000; // 2km radius
      
      // Query for hospitals, clinics, and pharmacies
      final String query = '''
      [bbox:${lat - 0.02},${lon - 0.02},${lat + 0.02},${lon + 0.02}];
      (
        node["amenity"="hospital"];
        node["amenity"="clinic"];
        node["amenity"="pharmacy"];
        way["amenity"="hospital"];
        way["amenity"="clinic"];
        way["amenity"="pharmacy"];
      );
      out center;
      ''';

      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        body: query,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> elements = data['elements'] ?? [];

        final List<POI> pois = [];
        for (var element in elements) {
          String type = 'unknown';
          if (element['tags']?['amenity'] == 'hospital') {
            type = 'hospital';
          } else if (element['tags']?['amenity'] == 'clinic') {
            type = 'clinic';
          } else if (element['tags']?['amenity'] == 'pharmacy') {
            type = 'pharmacy';
          }

          try {
            final poi = POI.fromJson(element, type);
            pois.add(poi);
          } catch (e) {
            continue;
          }
        }

        if (mounted) {
          setState(() {
            nearbyPOIs = pois;
          });
        }
      }
    } catch (e) {
      print('Error fetching POIs: $e');
    }
  }

  Color getMarkerColor(String type) {
    switch (type) {
      case 'hospital':
        return Colors.red;
      case 'clinic':
        return Colors.orange;
      case 'pharmacy':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  IconData getMarkerIcon(String type) {
    switch (type) {
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'pharmacy':
        return Icons.local_pharmacy;
      default:
        return Icons.location_on;
    }
  }

  String getMarkerLabel(String type) {
    switch (type) {
      case 'hospital':
        return 'Hospital';
      case 'clinic':
        return 'Clinic';
      case 'pharmacy':
        return 'Pharmacy';
      default:
        return 'POI';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Medical Services"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                'Found ${nearbyPOIs.length} services',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : position == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Unable to get location'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: getLocation,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: mapController,
                      options: MapOptions(
                        initialCenter:
                            LatLng(position!.latitude, position!.longitude),
                        initialZoom: 15.0,
                        minZoom: 2.0,
                        maxZoom: 19.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.basemaps.cartocdn.com/light_nolabels/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c', 'd'],
                          userAgentPackageName: 'com.example.frontend',
                          maxNativeZoom: 18,
                          maxZoom: 19,
                          tileSize: 256,
                        ),
                        TileLayer(
                          urlTemplate:
                              'https://{s}.basemaps.cartocdn.com/light_only_labels/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c', 'd'],
                          userAgentPackageName: 'com.example.frontend',
                          maxNativeZoom: 18,
                          maxZoom: 19,
                          tileSize: 256,
                        ),
                        MarkerLayer(
                          markers: [
                            // User location marker
                            Marker(
                              point: LatLng(
                                position!.latitude,
                                position!.longitude,
                              ),
                              width: 60,
                              height: 60,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                            // POI markers
                            ...nearbyPOIs.map((poi) {
                              return Marker(
                                point: LatLng(poi.latitude, poi.longitude),
                                width: 50,
                                height: 50,
                                child: GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text(poi.name),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Type: ${getMarkerLabel(poi.type)}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Lat: ${poi.latitude.toStringAsFixed(4)}\nLon: ${poi.longitude.toStringAsFixed(4)}',
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                            if (poi.address != null)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(
                                                        top: 8.0),
                                                child: Text(
                                                  'Address: ${poi.address}',
                                                  style: const TextStyle(
                                                      fontSize: 12),
                                                ),
                                              ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('Close'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: getMarkerColor(poi.type),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: getMarkerColor(poi.type)
                                              .withOpacity(0.5),
                                          blurRadius: 6,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      getMarkerIcon(poi.type),
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ],
                    ),
                    // Legend
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Legend',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildLegendItem(Colors.red, Icons.local_hospital,
                                'Hospital'),
                            _buildLegendItem(Colors.orange,
                                Icons.medical_services, 'Clinic'),
                            _buildLegendItem(
                                Colors.green, Icons.local_pharmacy, 'Pharmacy'),
                            _buildLegendItem(
                                Colors.blue, Icons.location_on, 'Your Location'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: getLocation,
        tooltip: 'Refresh Location',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildLegendItem(Color color, IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }
}