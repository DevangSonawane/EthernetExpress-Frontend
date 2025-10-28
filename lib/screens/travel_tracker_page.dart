import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';

class TravelTrackerPage extends StatefulWidget {
  @override
  _TravelTrackerPageState createState() => _TravelTrackerPageState();
}

class _TravelTrackerPageState extends State<TravelTrackerPage> {
  String selectedMenu = 'Tracker';
  String selectedVehicle = 'Vehicle 1';
  bool isTracking = false;
  double distance = 0.0;
  String? errorMessage;
  bool locationPermissionGranted = false;

  GoogleMapController? mapController;
  StreamSubscription<Position>? positionStream;
  Position? lastPosition;

  // Initial camera position (Mumbai as default)
  static final CameraPosition _kInitialPosition = CameraPosition(
    target: LatLng(19.0760, 72.8777),
    zoom: 14.0,
  );

  List<Map<String, dynamic>> timelineTrips = [
    {"date": "07 Oct", "distance": 12.5, "payout": 37.5, "vehicle": "Bike"},
    {"date": "06 Oct", "distance": 8.2, "payout": 24.6, "vehicle": "Car"},
    {"date": "05 Oct", "distance": 15.0, "payout": 45.0, "vehicle": "Person"},
  ];

  List<Map<String, dynamic>> payoutData = [
    {"date": "07 Oct", "km": 12.5},
    {"date": "06 Oct", "km": 8.2},
    {"date": "05 Oct", "km": 15.0},
  ];

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    try {
      final status = await Permission.location.status;
      setState(() {
        locationPermissionGranted = status.isGranted;
      });
    } catch (e) {
      print('Error checking location permission: $e');
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      setState(() {
        locationPermissionGranted = status.isGranted;
        if (!status.isGranted) {
          errorMessage = 'Location permission is required for tracking';
        }
      });
    } catch (e) {
      print('Error requesting location permission: $e');
      setState(() {
        errorMessage = 'Error requesting location permission';
      });
    }
  }

  void toggleTracking() async {
    if (!isTracking) {
      if (!locationPermissionGranted) {
        await _requestLocationPermission();
        if (!locationPermissionGranted) return;
      }
      await startTracking();
    } else {
      stopTracking();
    }
  }

  Future<void> startTracking() async {
    try {
      setState(() {
        errorMessage = null;
      });

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          errorMessage = 'Location services are disabled. Please enable them.';
        });
        bool enabled = await Geolocator.openLocationSettings();
        if (!enabled) return;
      }

      setState(() {
        isTracking = true;
        distance = 0.0;
        lastPosition = null;
      });

      // Get initial position
      Position initialPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      ).timeout(Duration(seconds: 10));

      lastPosition = initialPosition;

      // Move camera to current position
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLng(
            LatLng(initialPosition.latitude, initialPosition.longitude),
          ),
        );
      }

      // Start listening to position updates
      positionStream =
          Geolocator.getPositionStream(
            locationSettings: LocationSettings(
              accuracy: LocationAccuracy.best,
              distanceFilter: 10, // Update every 10 meters
            ),
          ).listen(
            (Position position) {
              if (lastPosition != null) {
                double distanceInMeters = Geolocator.distanceBetween(
                  lastPosition!.latitude,
                  lastPosition!.longitude,
                  position.latitude,
                  position.longitude,
                );
                setState(() {
                  distance += distanceInMeters / 1000; // Convert to km
                });
              }

              lastPosition = position;

              // Update map camera position
              if (mapController != null) {
                mapController!.animateCamera(
                  CameraUpdate.newLatLng(
                    LatLng(position.latitude, position.longitude),
                  ),
                );
              }
            },
            onError: (error) {
              print('Location stream error: $error');
              setState(() {
                errorMessage = 'Location tracking error: $error';
              });
            },
          );
    } catch (e) {
      print('Error starting tracking: $e');
      setState(() {
        isTracking = false;
        errorMessage = 'Failed to start tracking: ${e.toString()}';
      });
    }
  }

  void stopTracking() {
    positionStream?.cancel();
    setState(() {
      isTracking = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check, color: Colors.white),
            SizedBox(width: 8),
            Text("Travel tracking stopped"),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    // Show summary popup regardless of distance - remove the condition
    _showSummaryPopup();
  }

  void _showSummaryPopup() {
    // Use a small delay to ensure the snackbar is visible first
    Future.delayed(Duration(milliseconds: 500), () {
      showDialog(
        context: context,
        barrierDismissible: false, // User must tap button to close
        builder: (BuildContext context) {
          return TravelSummaryPopup(totalDistance: distance);
        },
      );
    });
  }

  void shareLocation() {
    if (lastPosition != null) {
      String googleMapsUrl =
          'https://www.google.com/maps?q=${lastPosition!.latitude},${lastPosition!.longitude}';
      Share.share(
        'Check out my current location:\n$googleMapsUrl\n\nLatitude: ${lastPosition!.latitude.toStringAsFixed(6)}\nLongitude: ${lastPosition!.longitude.toStringAsFixed(6)}',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location not available yet'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    positionStream?.cancel();
    mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentMonth = DateFormat('MMMM yyyy').format(DateTime.now());
    double totalPayout = payoutData.fold<double>(
      0.0,
      (sum, item) => sum + ((item['km'] as double) * 3.0),
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Travel Tracker', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            // Error message
            if (errorMessage != null)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 18),
                      onPressed: () {
                        setState(() {
                          errorMessage = null;
                        });
                      },
                    ),
                  ],
                ),
              ),

            // Permission warning
            if (!locationPermissionGranted && selectedMenu == "Tracker")
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Location permission required for tracking',
                        style: TextStyle(color: Colors.orange[800]),
                      ),
                    ),
                    TextButton(
                      onPressed: _requestLocationPermission,
                      child: Text('Grant'),
                    ),
                  ],
                ),
              ),

            // Top menu
            Container(
              margin: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['Tracker', 'Timeline', 'Payout'].map((menu) {
                  bool isSelected = selectedMenu == menu;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMenu = menu;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 20,
                      ),
                      margin: EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        menu,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 16),

            // Conditional content based on selected menu
            if (selectedMenu == "Tracker") ...[
              // Vehicle selection
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicle Type',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Select your mode of transport',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      SizedBox(height: 8),
                      DropdownButton<String>(
                        value: selectedVehicle,
                        isExpanded: true,
                        items: ['Vehicle 1', 'Vehicle 2', 'Vehicle 3']
                            .map(
                              (vehicle) => DropdownMenuItem(
                                value: vehicle,
                                child: Text(vehicle),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedVehicle = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Travel Tracker Box
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.map, color: Colors.black),
                              SizedBox(width: 6),
                              Text(
                                'Travel Tracking',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          if (isTracking)
                            Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Text(
                        '${distance.toStringAsFixed(2)} km',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Distance tracked today',
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 16),

                      // Start/Stop Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(
                            isTracking ? Icons.stop : Icons.play_arrow,
                          ),
                          onPressed: locationPermissionGranted
                              ? toggleTracking
                              : _requestLocationPermission,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isTracking
                                ? Colors.red
                                : Colors.black,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          label: Text(
                            locationPermissionGranted
                                ? (isTracking
                                      ? 'Stop Tracking'
                                      : 'Start Tracking')
                                : 'Grant Permission First',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),

                      // Share button
                      if (isTracking)
                        Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.share),
                              onPressed: shareLocation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                'Share Current Location',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Google Map
              Expanded(
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: GoogleMap(
                      initialCameraPosition: _kInitialPosition,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      mapType: MapType.normal,
                      onMapCreated: (GoogleMapController controller) {
                        mapController = controller;
                      },
                      zoomControlsEnabled: true,
                      compassEnabled: true,
                    ),
                  ),
                ),
              ),
            ] else if (selectedMenu == "Timeline") ...[
              // Timeline content
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: Colors.grey[100],
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Travel History",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Your daily travel records",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 16),
                          Column(
                            children: timelineTrips.map((trip) {
                              IconData vehicleIcon = Icons.directions_bike;
                              if (trip["vehicle"] == "Car")
                                vehicleIcon = Icons.directions_car;
                              if (trip["vehicle"] == "Person")
                                vehicleIcon = Icons.directions_walk;

                              return Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Icon(
                                        vehicleIcon,
                                        size: 32,
                                        color: Colors.black,
                                      ),
                                      SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            trip["date"],
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            "${(trip["distance"] as double).toStringAsFixed(2)} km",
                                            style: TextStyle(
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Spacer(),
                                      Text(
                                        "₹${(trip["payout"] as double).toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green[700],
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Payout content
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: Colors.grey[100],
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Monthly Payout",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "$currentMonth - ₹3 per km",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 16),
                          ...payoutData.map((p) {
                            final double km = (p['km'] as double);
                            final double total = km * 3.0;
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade400),
                                color: Colors.white,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['date'] as String,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "${km.toStringAsFixed(2)} km × ₹3 = ₹${total.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "₹${total.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[700],
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          SizedBox(height: 16),
                          Container(
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade600),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Payout",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "₹${totalPayout.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TravelSummaryPopup extends StatelessWidget {
  final double totalDistance;
  TravelSummaryPopup({required this.totalDistance});

  @override
  Widget build(BuildContext context) {
    double payout = totalDistance * 3;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 24), // For centering
                Text(
                  "Travel Summary",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, color: Colors.black),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              "Today's travel completed",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 48),
                  SizedBox(height: 16),
                  Text(
                    "${totalDistance.toStringAsFixed(2)} km",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Total distance",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    "Payout",
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "₹${payout.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.green[700],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "@ ₹3 per km",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text("Done", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
