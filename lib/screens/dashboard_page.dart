import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:itechseed_crm_ethernetxpress/screens/field_survey_page.dart';
import 'upload_activity_page.dart';
import 'expense_tracker.dart';
import 'travel_tracker_page.dart';
import 'new_subscription_page.dart';
import 'settings_page.dart';


class DashboardPage extends StatefulWidget {
  final String employeeName;
  final int employeeCount;

  DashboardPage({required this.employeeName, required this.employeeCount});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String greeting = '';
  String currentTime = '';
  String currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateDateTime();
  }

  void _updateDateTime() {
    DateTime now = DateTime.now();
    int hour = now.hour;

    if (hour >= 5 && hour < 12)
      greeting = 'Good Morning';
    else if (hour >= 12 && hour < 17)
      greeting = 'Good Afternoon';
    else
      greeting = 'Good Evening';

    currentDate = DateFormat('dd/MM/yyyy').format(now);
    currentTime = DateFormat('hh:mm a').format(now);

    Future.delayed(Duration(minutes: 1), _updateDateTime);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'LeadGen Field Team',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            double screenHeight = constraints.maxHeight;
            double screenWidth = constraints.maxWidth;
            bool isPortrait = screenHeight > screenWidth;

            return SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderSection(screenHeight, isPortrait),
                    SizedBox(height: screenHeight * 0.02),

                    _activitySquares(screenHeight, screenWidth, isPortrait),
                    SizedBox(height: screenHeight * 0.02),

                    _buildQuickActionsHeader(screenHeight),
                    SizedBox(height: screenHeight * 0.01),

                    _quickActionsGrid(
                      context,
                      screenHeight,
                      screenWidth,
                      isPortrait,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection(double screenHeight, bool isPortrait) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: TextStyle(
            fontSize: isPortrait ? screenHeight * 0.028 : screenHeight * 0.04,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: screenHeight * 0.01),
        Text(
          'Employee ${widget.employeeCount}',
          style: TextStyle(
            fontSize: isPortrait ? screenHeight * 0.02 : screenHeight * 0.03,
          ),
        ),
        SizedBox(height: screenHeight * 0.005),
        Text(
          'Date: $currentDate',
          style: TextStyle(
            fontSize: isPortrait ? screenHeight * 0.016 : screenHeight * 0.024,
            color: Colors.grey[700],
          ),
        ),
        Text(
          'Time: $currentTime',
          style: TextStyle(
            fontSize: isPortrait ? screenHeight * 0.016 : screenHeight * 0.024,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsHeader(double screenHeight) {
    return Text(
      'Quick Actions',
      style: TextStyle(
        fontSize: screenHeight * 0.022,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _activitySquares(
    double screenHeight,
    double screenWidth,
    bool isPortrait,
  ) {
    List<Map<String, dynamic>> activities = [
      {
        'title': 'Today\'s Activity',
        'value': '15',
        'icon': Icons.task_alt,
        'subtitle': 'Tasks completed',
      },
      {
        'title': 'KMs Tracked',
        'value': '24 km',
        'icon': Icons.directions_car,
        'subtitle': 'Distance traveled',
      },
      {
        'title': 'Pending Sync',
        'value': '3',
        'icon': Icons.sync,
        'subtitle': 'Activities pending',
      },
    ];

    return Container(
      height: isPortrait ? screenHeight * 0.15 : screenHeight * 0.25,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: activities.map((activity) {
          return Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.02),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        activity['icon'],
                        size: isPortrait
                            ? screenHeight * 0.03
                            : screenHeight * 0.05,
                        color: Colors.black,
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      Text(
                        activity['value'],
                        style: TextStyle(
                          fontSize: isPortrait
                              ? screenHeight * 0.022
                              : screenHeight * 0.035,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.004),
                      Text(
                        activity['subtitle'],
                        style: TextStyle(
                          fontSize: isPortrait
                              ? screenHeight * 0.012
                              : screenHeight * 0.02,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _quickActionsGrid(
    BuildContext context,
    double screenHeight,
    double screenWidth,
    bool isPortrait,
  ) {
    List<Map<String, dynamic>> actions = [
      {
        'title': 'Upload Activity',
        'subtitle': 'Record field activities',
        'icon': Icons.upload,
        'page': UploadActivityPage(),
      },
      {
        'title': 'New Subscription',
        'subtitle': 'Capture new leads',
        'icon': Icons.person_add,
        'page': NewSubscriptionPage(),
      },
      {
        'title': 'Expense Tracker',
        'subtitle': 'Submit bills & receipts',
        'icon': Icons.attach_money,
        'page': ExpenseTrackerPage(),
      },
      {
        'title': 'Travel Tracker',
        'subtitle': 'Track distance & routes',
        'icon': Icons.map,
        'page': TravelTrackerPage(),
      },
      {
        'title': 'Field Survey',
        'subtitle': 'Complete surveys',
        'icon': Icons.note_alt,
        'page': FieldSurveyPage(),
      },
      {
        'title': 'Settings',
        'subtitle': 'Account & preferences',
        'icon': Icons.settings,
        'page': SettingsPage(),
      },
    ];

    int crossAxisCount = _getCrossAxisCount(screenWidth, isPortrait);
    double aspectRatio = _getAspectRatio(screenWidth, screenHeight, isPortrait);

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: screenHeight * 0.015,
        crossAxisSpacing: screenWidth * 0.03,
        childAspectRatio: aspectRatio,
      ),
      itemBuilder: (context, index) {
        return _buildActionCard(
          context,
          actions[index],
          screenHeight,
          screenWidth,
          isPortrait,
        );
      },
    );
  }

  int _getCrossAxisCount(double screenWidth, bool isPortrait) {
    if (!isPortrait) return 4;
    if (screenWidth > 600) return 3;
    if (screenWidth > 400) return 2;
    return 2;
  }

  double _getAspectRatio(
    double screenWidth,
    double screenHeight,
    bool isPortrait,
  ) {
    if (!isPortrait) return 1.2;
    if (screenWidth > 600) return 1.0;
    if (screenWidth > 400) return 0.9;
    return 0.8;
  }

  Widget _buildActionCard(
    BuildContext context,
    Map<String, dynamic> action,
    double screenHeight,
    double screenWidth,
    bool isPortrait,
  ) {
    return Card(
      color: Colors.white, // <-- White background
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.grey[200], // Light grey tap effect
        highlightColor: Colors.transparent,
        onTap: () {
          if (action['page'] != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => action['page']),
            );
          }
        },
        child: Container(
          padding: EdgeInsets.all(screenWidth * 0.02),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isPortrait ? screenHeight * 0.06 : screenHeight * 0.08,
                height: isPortrait ? screenHeight * 0.06 : screenHeight * 0.08,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action['icon'],
                  color: Colors.white,
                  size: isPortrait ? screenHeight * 0.035 : screenHeight * 0.05,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  action['title'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isPortrait
                        ? screenHeight * 0.018
                        : screenHeight * 0.025,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: screenHeight * 0.005),
              Text(
                action['subtitle'],
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: isPortrait
                      ? screenHeight * 0.012
                      : screenHeight * 0.018,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
