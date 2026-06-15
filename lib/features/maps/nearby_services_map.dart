import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math' as math;
import '../../services/location_service.dart';

class POI {
  final String name;
  final double latitude;
  final double longitude;
  final String type; // hospital, clinic, pharmacy, landmark
  final String? address;
  final double? distance; // Distance in meters
  final String? phone;
  final String? website;

  POI({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.type,
    this.address,
    this.distance,
    this.phone,
    this.website,
  });

  factory POI.fromJson(Map<String, dynamic> json, String type) {
    return POI(
      name: json['tags']?['name'] ?? 'Unknown',
      latitude: json['lat']?.toDouble() ?? json['center']?['lat']?.toDouble() ?? 0.0,
      longitude: json['lon']?.toDouble() ?? json['center']?['lon']?.toDouble() ?? 0.0,
      type: type,
      address: json['tags']?['addr:full'] ?? 
               json['tags']?['addr:street'] ?? 
               json['tags']?['contact:email'],
      phone: json['tags']?['contact:phone'] ?? json['tags']?['phone'],
      website: json['tags']?['website'] ?? json['tags']?['contact:website'],
    );
  }

  // Calculate distance from user location
  double calculateDistance(double userLat, double userLon) {
    const R = 6371000; // Earth's radius in meters
    final dLat = (latitude - userLat) * math.pi / 180.0;
    final dLon = (longitude - userLon) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(userLat * math.pi / 180.0) *
            math.cos(latitude * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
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
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> fetchNearbyPOIs(double lat, double lon) async {
    try {
      // Create bounding box with proper calculation (approximately 3km radius)
      final latOffset = 0.027; // ~3km
      final lonOffset = 0.027;
      
      // Comprehensive query for medical facilities and landmarks
      final String query = '''
      [out:json];
      [bbox:${lat - latOffset},${lon - lonOffset},${lat + latOffset},${lon + lonOffset}];
      (
        node["amenity"="hospital"]["emergency"="yes"];
        node["amenity"="hospital"];
        node["amenity"="emergency"];
        node["amenity"="clinic"];
        node["amenity"="pharmacy"];
        node["shop"="pharmacy"];
        node["shop"="medical"];
        node["amenity"="doctors"];
        node["amenity"="dentist"];
        node["building"="hospital"];
        way["amenity"="hospital"]["emergency"="yes"];
        way["amenity"="hospital"];
        way["amenity"="emergency"];
        way["amenity"="clinic"];
        way["amenity"="pharmacy"];
        way["shop"="pharmacy"];
        way["shop"="medical"];
        way["amenity"="doctors"];
        way["amenity"="dentist"];
        relation["amenity"="hospital"]["emergency"="yes"];
        relation["amenity"="hospital"];
      );
      out center;
      ''';

      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        body: query,
        headers: {'User-Agent': 'MedicalAppMap/1.0'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> elements = data['elements'] ?? [];

        final List<POI> pois = [];
        
        for (var element in elements) {
          if (element['lat'] == null || element['lon'] == null) {
            // Skip elements without valid coordinates
            if (element['center'] == null) continue;
          }

          String type = 'unknown';
          final amenity = element['tags']?['amenity'];
          final shop = element['tags']?['shop'];
          final building = element['tags']?['building'];
          final emergency = element['tags']?['emergency'];

          // Classify POI type
          if (amenity == 'hospital' || building == 'hospital') {
            type = emergency == 'yes' ? 'emergency' : 'hospital';
          } else if (amenity == 'emergency') {
            type = 'emergency';
          } else if (amenity == 'clinic') {
            type = 'clinic';
          } else if (amenity == 'pharmacy' || shop == 'pharmacy') {
            type = 'pharmacy';
          } else if (shop == 'medical') {
            type = 'medical_shop';
          } else if (amenity == 'doctors' || amenity == 'dentist') {
            type = 'clinic';
          } else {
            continue;
          }

          try {
            var poi = POI.fromJson(element, type);
            // Calculate distance from user location
            final distance = poi.calculateDistance(lat, lon);
            poi = POI(
              name: poi.name,
              latitude: poi.latitude,
              longitude: poi.longitude,
              type: poi.type,
              address: poi.address,
              distance: distance,
              phone: poi.phone,
              website: poi.website,
            );
            pois.add(poi);
          } catch (e) {
            // Error parsing POI - continue to next
            continue;
          }
        }

        // Sort by distance
        pois.sort((a, b) => (a.distance ?? 999999).compareTo(b.distance ?? 999999));

        if (mounted) {
          setState(() {
            nearbyPOIs = pois;
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      // Error fetching POIs
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching services: $e')),
        );
      }
    }
  }

  Color getMarkerColor(String type) {
    switch (type) {
      case 'emergency':
        return Colors.red;
      case 'hospital':
        return Colors.red.shade400;
      case 'clinic':
        return Colors.orange;
      case 'pharmacy':
        return Colors.green;
      case 'medical_shop':
        return Colors.green.shade600;
      default:
        return Colors.blue;
    }
  }

  IconData getMarkerIcon(String type) {
    switch (type) {
      case 'emergency':
        return Icons.emergency;
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'pharmacy':
        return Icons.local_pharmacy;
      case 'medical_shop':
        return Icons.store;
      default:
        return Icons.location_on;
    }
  }

  String getMarkerLabel(String type) {
    switch (type) {
      case 'emergency':
        return 'Emergency';
      case 'hospital':
        return 'Hospital';
      case 'clinic':
        return 'Clinic';
      case 'pharmacy':
        return 'Pharmacy';
      case 'medical_shop':
        return 'Medical Shop';
      default:
        return 'POI';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medical Emergency Services & Landmarks"),
        backgroundColor: Colors.deepOrange,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Found: ${nearbyPOIs.length}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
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
                              'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                          userAgentPackageName: 'com.example.frontend',
                          maxNativeZoom: 19,
                          maxZoom: 19,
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
                                      color: Colors.blue.withValues(alpha: 0.5),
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
                                        title: Text(
                                          poi.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: getMarkerColor(poi.type)
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: getMarkerColor(
                                                        poi.type),
                                                  ),
                                                ),
                                                child: Text(
                                                  getMarkerLabel(poi.type),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: getMarkerColor(
                                                        poi.type),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              if (poi.distance != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          bottom: 8.0),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.route,
                                                        size: 18,
                                                        color: Colors.grey,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        poi.distance! < 1000
                                                            ? '${poi.distance!.toStringAsFixed(0)}m away'
                                                            : '${(poi.distance! / 1000).toStringAsFixed(2)}km away',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4.0),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.location_on,
                                                      size: 16,
                                                      color: Colors.grey,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        '${poi.latitude.toStringAsFixed(4)}, ${poi.longitude.toStringAsFixed(4)}',
                                                        style: const TextStyle(
                                                            fontSize: 12,
                                                            color: Colors.grey),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (poi.address != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 8.0),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      const Row(
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .location_city,
                                                            size: 16,
                                                            color:
                                                                Colors.grey,
                                                          ),
                                                          SizedBox(width: 8),
                                                          Text(
                                                            'Address:',
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 4.0),
                                                        child: Text(
                                                          poi.address!,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 12),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (poi.phone != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 8.0),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.phone,
                                                        size: 16,
                                                        color: Colors.grey,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        poi.phone!,
                                                        style: const TextStyle(
                                                            fontSize: 12),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (poi.website != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 8.0),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.language,
                                                        size: 16,
                                                        color: Colors.grey,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          poi.website!,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color: Colors
                                                                    .blue,
                                                              ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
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
                                              .withValues(alpha: 0.5),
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
                            }),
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
                              color: Colors.black.withValues(alpha: 0.1),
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
                            _buildLegendItem(Colors.red, Icons.emergency, 'Emergency'),
                            _buildLegendItem(Colors.red.shade400, Icons.local_hospital, 'Hospital'),
                            _buildLegendItem(Colors.orange, Icons.medical_services, 'Clinic'),
                            _buildLegendItem(Colors.green, Icons.local_pharmacy, 'Pharmacy'),
                            _buildLegendItem(Colors.green.shade600, Icons.store, 'Medical Shop'),
                            _buildLegendItem(Colors.blue, Icons.location_on, 'Your Location'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'list_btn',
            mini: true,
            onPressed: () => _showServicesList(context),
            tooltip: 'Services List',
            backgroundColor: Colors.orange,
            child: const Icon(Icons.list),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'refresh_btn',
            onPressed: getLocation,
            tooltip: 'Refresh Location',
            backgroundColor: Colors.deepOrange,
            child: const Icon(Icons.refresh),
          ),
        ],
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

  void _showServicesList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.9,
        initialChildSize: 0.7,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nearby Medical Services (${nearbyPOIs.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              if (nearbyPOIs.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No services found nearby',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: nearbyPOIs.length,
                    itemBuilder: (context, index) {
                      final poi = nearbyPOIs[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: getMarkerColor(poi.type),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              getMarkerIcon(poi.type),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            poi.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  getMarkerLabel(poi.type),
                                  style: TextStyle(
                                    color: getMarkerColor(poi.type),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              if (poi.distance != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    poi.distance! < 1000
                                        ? '${poi.distance!.toStringAsFixed(0)}m away'
                                        : '${(poi.distance! / 1000).toStringAsFixed(2)}km away',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                          trailing: const Icon(Icons.location_on_outlined),
                          onTap: () {
                            Navigator.pop(context);
                            // Center map on this POI
                            mapController.move(
                              LatLng(poi.latitude, poi.longitude),
                              17.0,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }
}
