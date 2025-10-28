import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'dashboard_page.dart';

class FieldSurveyPage extends StatefulWidget {
  @override
  _FieldSurveyPageState createState() => _FieldSurveyPageState();
}

class _FieldSurveyPageState extends State<FieldSurveyPage> {
  // Survey fields
  String? q1Answer;
  List<String> q2Answers = [];
  String? q3Answer;
  TextEditingController q4Controller = TextEditingController();

  // Auto-capture fields
  String? location;
  String? latitude;
  String? longitude;
  String? dateTime;

  bool allFilled = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        latitude = pos.latitude.toStringAsFixed(4);
        longitude = pos.longitude.toStringAsFixed(4);
        location = "Auto Location"; // placeholder
        dateTime = DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());
        _checkAllFilled();
      });
    } catch (e) {
      print("Location error: $e");
    }
  }

  void _checkAllFilled() {
    setState(() {
      allFilled =
          q1Answer != null &&
          q2Answers.isNotEmpty &&
          q3Answer != null &&
          q4Controller.text.trim().isNotEmpty &&
          location != null &&
          latitude != null &&
          longitude != null &&
          dateTime != null;
    });
  }

  void _toggleQ2Answer(String val) {
    setState(() {
      if (q2Answers.contains(val))
        q2Answers.remove(val);
      else
        q2Answers.add(val);
      _checkAllFilled();
    });
  }

  void _submitSurvey() {
    if (allFilled) {
      // Show custom SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.white,
          content: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(6),
                child: Icon(Icons.check, color: Colors.white, size: 20),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Survey submitted successfully",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );

      // Navigate to Survey Completed page after a short delay
      Future.delayed(Duration(milliseconds: 500), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SurveyCompletedPage()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Field Survey", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _surveyHeader(),
            SizedBox(height: 16),
            _question1(),
            SizedBox(height: 12),
            _question2(),
            SizedBox(height: 12),
            _question3(),
            SizedBox(height: 12),
            _question4(),
            SizedBox(height: 12),
            _autoCaptureBox(),
            SizedBox(height: 50),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: allFilled ? () {} : null,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  "Save Offline",
                  style: TextStyle(
                    color: allFilled ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _submitSurvey,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text("Save & Submit"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _surveyHeader() {
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Customer Satisfaction Survey",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 4),
          Text(
            "Please help us to improve our services",
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _question1() {
    List<String> options = ["Excellent", "Good", "Average", "Poor"];
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "How would you rate our services? *",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          ...options.map(
            (opt) => GestureDetector(
              onTap: () {
                setState(() {
                  q1Answer = opt;
                  _checkAllFilled();
                });
              },
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    margin: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: q1Answer == opt
                        ? Icon(Icons.check, size: 16, color: Colors.green)
                        : null,
                  ),
                  SizedBox(width: 8),
                  Text(opt),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _question2() {
    List<String> options = [
      "Easy to use",
      "Fast Service",
      "Good support",
      "Competitive pricing",
    ];
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Which feature do you like most?",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            "(Select all that apply)",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          SizedBox(height: 8),
          ...options.map(
            (opt) => GestureDetector(
              onTap: () => _toggleQ2Answer(opt),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    margin: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: q2Answers.contains(opt)
                        ? Icon(Icons.check, size: 16, color: Colors.green)
                        : null,
                  ),
                  SizedBox(width: 8),
                  Text(opt),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _question3() {
    List<String> options = ["Option 1", "Option 2", "Option 3", "Option 4"];
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "How did you hear about us? *",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: DropdownButton<String>(
              hint: Text("Select an option"),
              value: q3Answer,
              isExpanded: true,
              underline: SizedBox(),
              items: options
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  q3Answer = val;
                  _checkAllFilled();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _question4() {
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Any additional feedback or suggestions?",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          TextField(
            controller: q4Controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: "Enter your detailed answer",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onChanged: (_) => _checkAllFilled(),
          ),
        ],
      ),
    );
  }

  Widget _autoCaptureBox() {
    return _roundedBox(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text(
                "Auto-Captured",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          Text(
            "Location and time information",
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          SizedBox(height: 10),
          if (location != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.black),
                    SizedBox(width: 8),
                    Text("$location\nLat: $latitude\nLong: $longitude"),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.black),
                    SizedBox(width: 8),
                    Text("$dateTime"),
                  ],
                ),
              ],
            )
          else
            Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  Widget _roundedBox(Widget child, {Color? color}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------
// Survey Completed Page
// ---------------------------------------------------
class SurveyCompletedPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Survey Completed", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(height: 20),
            _roundedBox(
              Column(
                children: [
                  Icon(Icons.check_circle, size: 60, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    "Survey Completed",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Thank you for your feedback",
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
              color: Colors.green[50],
            ),
            SizedBox(height: 16),
            _roundedBox(
              Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.insert_chart, color: Colors.black, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Survey Stats",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statColumn("5", "Today"),
                      _statColumn("20", "This Month"),
                      _statColumn("\u20B9 1500", "Est. Payout"),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Center(
                      child: Text(
                        "View Past Responses",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => FieldSurveyPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text("Take Another Survey"),
              ),
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DashboardPage(
                        employeeName: "John Doe",
                        employeeCount: 5,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  "Back to Home",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String number, String label) {
    return Column(
      children: [
        Text(
          number,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _roundedBox(Widget child, {Color? color}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }
}
