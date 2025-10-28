import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class UploadActivityPage extends StatefulWidget {
  @override
  _UploadActivityPageState createState() => _UploadActivityPageState();
}

class _UploadActivityPageState extends State<UploadActivityPage> {
  String? selectedBusinessUnit;
  String? selectedActivityType;
  String? remarks;
  File? _image;
  String? location;
  String? latitude;
  String? longitude;
  String? dateTime;
  bool isFormComplete = false;

  final picker = ImagePicker();
  final _remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  // Get current position & reverse geocode
  Future<void> _getLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      setState(() {
        latitude = position.latitude.toString();
        longitude = position.longitude.toString();
        location =
            "${place.locality}, ${place.administrativeArea}, ${place.country}";
        dateTime = DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());
      });
    } catch (e) {
      setState(() {
        location = "Location unavailable";
        latitude = "-";
        longitude = "-";
        dateTime = DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());
      });
    }
  }

  // Capture image from camera
  Future<void> _capturePhoto() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      _checkFormCompletion();
    }
  }

  // Check if form is complete
  void _checkFormCompletion() {
    setState(() {
      isFormComplete =
          selectedBusinessUnit != null &&
          selectedActivityType != null &&
          _image != null &&
          latitude != null &&
          longitude != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Upload Activity", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailsBox(),
            SizedBox(height: 16),
            _mediaBox(),
            SizedBox(height: 16),
            _autoCaptureBox(),
            SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  // Details Section
  Widget _detailsBox() {
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Details",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          Text(
            "Activity information",
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          SizedBox(height: 16),
          _dropdownField(
            "Business Unit *",
            selectedBusinessUnit,
            (val) => setState(() => selectedBusinessUnit = val),
            "Select business unit",
            
          ),
          SizedBox(height: 12),
          _dropdownField(
            "Activity Type *",
            selectedActivityType,
            (val) => setState(() => selectedActivityType = val),
            "Select activity type"
          ),
          SizedBox(height: 12),
          TextField(
            controller: _remarksController,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: "Remarks",
              hintText: "Optional remarks (max 200 characters)",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onChanged: (value) {
              remarks = value;
            },
          ),
        ],
      ),
    );
  }

  // Dropdown Field
  Widget _dropdownField(
    String label,
    String? value,
    Function(String?) onChanged,
    String hintText, // Added hint text parameter
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[700])),
        SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[200], // Grey background
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButton<String>(
            isExpanded: true,
            underline: SizedBox(),
            hint: Text(hintText, style: TextStyle(color: Colors.grey[600])),
            value: value,
            items: [
              'N/A 1',
              'N/A 2',
              'N/A 3',
              'N/A 4',
              'N/A 5',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) {
              onChanged(val);
              _checkFormCompletion();
            },
          ),
        ),
      ],
    );
  }


  // Media Section
  Widget _mediaBox() {
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Media",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          Text(
            "Capture activity photo",
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          SizedBox(height: 16),
          GestureDetector(
            onTap: _capturePhoto,
            child: _image == null
                ? Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(child: Icon(Icons.camera_alt, size: 50)),
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(
                          _image!,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _image = null;
                              _checkFormCompletion();
                            });
                          },
                          child: CircleAvatar(
                            backgroundColor: Colors.red,
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // Auto-Capture Section
  Widget _autoCaptureBox() {
    return _roundedBox(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Auto-Captured
            Row(
              children: [
                Icon(Icons.check, color: Colors.green, size: 24),
                SizedBox(width: 8),
                Text(
                  "Auto-Captured",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            SizedBox(height: 14),
            // Header
            Text(
              "Location and time information",
              style: TextStyle(fontSize: 15, color: Colors.grey[800]),
            ),
            SizedBox(height: 14),

            // Actual Info
            if (location != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on, color: Colors.black, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$location",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "$latitude",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              "$longitude",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.black, size: 20),
                      SizedBox(width: 12),
                      Text(
                        "$dateTime",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else
              Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }


  // Bottom Buttons
  Widget _bottomBar() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: isFormComplete ? () {} : null,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.black),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Save Offline",
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: isFormComplete ? () {} : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Save & Submit",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Rounded Box Widget
  Widget _roundedBox(Widget child) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }
}
