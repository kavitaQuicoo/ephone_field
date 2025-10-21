import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/loadder.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/route_steper.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/vehicle_assets_provider.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/date_filter_option_model.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/my_activity_state.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/trip_details_screen.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:quicoo_driver_app/injection_container.dart';
import 'package:sizer/sizer.dart';

class MyActivityScreen extends StatelessWidget {
  static const String routeName = "MyActivityScreen";
  const MyActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StateContainerProvider(
      create: (context) {
        return MyActivityState(sl());
      },
      builder: (context, child) {
        return _Content();
      },
    );
  }
}

class _Content extends StatefulWidget {
  const _Content();

  @override
  State<_Content> createState() => __ContentState();
}

class __ContentState extends State<_Content>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Add listener to tab changes
    _tabController.addListener(_handleTabChange);

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEarningsData();
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  // Handle tab changes
  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        // This will trigger a rebuild with the new tab filter
      });
      _loadEarningsData();
    }
  }

  String value = "All"; // Set default value instead of null
  DateTimeRange? selectedRange;
  DateFilterOptionModel selectedDate = DateFilterOptionModel.today;

  // Add type filter based on selected tab
  String? _getCurrentTypeFilter() {
    switch (_tabController.index) {
      case 0:
        return null; // "All" tab - no type filter
      case 1:
        return "RIDE"; // "Rides" tab
      case 2:
        return "RENTAL"; // "Hire Vehicle" tab
      default:
        return null;
    }
  }

  Widget _buildActivityItem({
    required String time,
    required String date,
    required String startLocation,
    required String endLocation,
    required String status,
    required String vehicleType,
    required double amount,
    required EarningModel model,
    bool isOngoing = false,
  }) {
    Widget statusIndicator;

    if (status == "Completed" || status == "EndedEarly") {
      statusIndicator = SizedBox();
    } else if (status == "Cancelled") {
      statusIndicator = Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5.63),
        decoration: BoxDecoration(
          color: Color(0xFF58625B),
          borderRadius: BorderRadius.circular(18.75),
          border: Border.all(color: Color(0xFFDBDCDB), width: 0.63),
        ),
        child: Text(
          "Cancelled",
          style: TextStyle(
            fontFamily: "SF UI Display",
            fontWeight: FontWeight.w500,
            fontSize: 10,
            height: 1.25,
            letterSpacing: 0.0,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      );
    } else {
      // On Going
      statusIndicator = Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5.63),
        decoration: BoxDecoration(
          color: Color(0xFF369FD9),
          borderRadius: BorderRadius.circular(18.75),
          border: Border.all(color: Color(0xFF369FD9), width: 0.63),
        ),
        child: Text(
          "On Going",
          style: TextStyle(
            fontFamily: "SF UI Display",
            fontWeight: FontWeight.w500,
            fontSize: 10,
            height: 1.25,
            letterSpacing: 0.0,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TripDetailsScreen(model)),
        );
      },
      child: Container(
        margin: status == "Ongoing"
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isOngoing ? Color(0xFFE6F2F9) : Colors.white,
          border: Border(
            top: BorderSide(
              color: status == "Ongoing" ? Color(0xFFBABABA) : Colors.white,
              width: 1.0,
            ),
            bottom: BorderSide(
              color: status == "Ongoing"
                  ? Color(0xFFBABABA)
                  : Color(0xFFEEEEEE),
              width: 1.0,
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First row with time and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (!isOngoing)
                      Row(
                        children: [
                          Text(
                            "$date",
                            style: TextStyle(
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.0,
                              letterSpacing: 0.0,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    if (isOngoing)
                      Text(
                        "$time drop-off",
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize:
                              status != "Cancelled" && status != "Completed"
                              ? 16
                              : 14,
                          height: 1.0,
                          letterSpacing: 0.0,
                          color: Colors.black,
                        ),
                      ),
                    SizedBox(width: 20),
                    statusIndicator,
                  ],
                ),
                if (isOngoing)
                  Container(
                    width: 48,
                    height: 48,
                    margin: EdgeInsets.only(top: 2.h),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFAFAFA),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        model.profilePic,
                        fit: BoxFit.cover,
                        width: 48,
                        height: 48,
                        errorBuilder: (context, error, stackTrace) {
                          return Assets.images.userProfile.image();
                        },
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Center(child: CircularProgressIndicator());
                        },
                      ),
                    ),
                  ),
                if (!isOngoing)
                  Text(
                    "\$${(amount).toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontFamily: "SF UI Display",
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      height: 17 / 16,
                      letterSpacing: 0.0,
                      color: Colors.black,
                    ),
                  ),
              ],
            ),

            // Vehicle type label
            Text(
              "${vehicleType}",
              style: TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 17 / 12,
                letterSpacing: 0.0,
                color: Color(0xFF6A6A6A),
              ),
            ),
            SizedBox(height: 10),

            // Route display
            if (isOngoing)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Color(0xFFB12222),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color(0xFFFC4121),
                            width: 2,
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        startLocation,
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          height: 17 / 14,
                          letterSpacing: 0.0,
                          color: Color(0xFF6A6A6A),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final roadWidth = constraints.maxWidth;
                      final progress = 0.5;
                      final carX = roadWidth * progress - 60;
                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Color(0xFF00C853),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Positioned(
                            left: carX.clamp(0, roadWidth - 120),
                            top: -60,
                            child: Image.asset(
                              "assets/dashboard/my_activity_car.png",
                              width: 120,
                              height: 120,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: Color(0xFFB12222),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Color(0xFFFC4121),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (isOngoing) SizedBox(height: 20),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: RouteStepper(
                      showDistance: false,
                      coordinates: model.coordinates,
                    ),
                  ),
                  if (!isOngoing)
                    Column(
                      children: [
                        Image.asset(
                          VehicleAssets.getAssetForType(vehicleType),
                          width: 84,
                          height: 86,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String formatCompletedAt(String? raw) {
    if (raw == null || raw.isEmpty) return "";

    try {
      DateTime? parsed;

      // ✅ Try ISO 8601 format first (e.g. "2025-10-08T09:30:00Z")
      parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        // Always treat incoming as UTC then convert
        final utcDate = parsed.isUtc ? parsed : parsed.toUtc();
        return DateFormat("dd MMM yyyy, hh:mm a").format(utcDate.toLocal());
      }

      // ✅ Fallback for MySQL style: "2025-10-03 19:21:00"
      final mysqlParsed = DateFormat("yyyy-MM-dd HH:mm:ss").parseUtc(raw);
      return DateFormat("dd MMM yyyy, hh:mm a").format(mysqlParsed.toLocal());
    } catch (e) {
      return raw; // parsing fail ho to raw string dikha do
    }
  }

  void _loadEarningsData() {
    final state = context.read<MyActivityState>();

    // Calculate date range based on selected filter
    DateTime? fromDate;
    DateTime? toDate;

    if (selectedRange != null) {
      fromDate = selectedRange!.start;
      toDate = selectedRange!.end;
    } else {
      // Use the dates from the selected DateFilterOptionModel
      fromDate = selectedDate.from;
      toDate = selectedDate.to;
    }

    // Pass null for status if "All" is selected, otherwise pass the specific status
    final statusFilter = value == "All" ? null : value;

    // Get type filter based on selected tab
    final typeFilter = _getCurrentTypeFilter();

    print(
      "===Calling API with fromDate: $fromDate, toDate: $toDate, status: $statusFilter, type: $typeFilter",
    );

    setState(() {
      // This will trigger a rebuild which will call the future function
    });

    // Call the API method with type filter
    state.getEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: statusFilter,
      type: typeFilter, // Add type filter based on selected tab
    );
  }

  Future<ApiResponse<void>> _getEarningsData() async {
    final state = context.read<MyActivityState>();

    // Calculate date range based on selected filter
    DateTime? fromDate;
    DateTime? toDate;

    if (selectedRange != null) {
      fromDate = selectedRange!.start;
      toDate = selectedRange!.end;
    } else {
      // Use the dates from the selected DateFilterOptionModel
      fromDate = selectedDate.from;
      toDate = selectedDate.to;
    }

    // Pass null for status if "All" is selected, otherwise pass the specific status
    final statusFilter = value == "All" ? null : value;

    // Get type filter based on selected tab
    final typeFilter = _getCurrentTypeFilter();

    return await state.getEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: statusFilter,
      type: typeFilter, // Add type filter based on selected tab
    );
  }

  // Modify the tab content builder to include pagination
  Widget _buildTabContent(String? typeFilter) {
    // Get key for FutureBuilder based on all filters and type
    final filterKey = ValueKey(
      '${typeFilter ?? "all"}_${selectedDate.name}_${value}_${selectedRange?.start}_${selectedRange?.end}',
    );

    return ListView(
      shrinkWrap: true,
      controller: _scrollController, // Add a scroll controller for detecting scroll position
      children: [

                SizedBox(height: 1.h),

        // Filter Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Date filter dropdown
              Container(
                width: 148,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(61),
                  border: Border.all(color: const Color(0xffE9E9E9), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      color: Color(0xff6A6A6A),
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    DropdownButton<DateFilterOptionModel>(
                      icon: const Icon(
                        Icons.keyboard_arrow_down_sharp,
                        color: Color(0xff6A6A6A),
                        size: 16,
                      ),
                      value: selectedDate,
                      isDense: true,
                      dropdownColor: Colors.white,
                      underline: const SizedBox(),
                      items: DateFilterOptionModel.allOptions.map((value) {
                        return DropdownMenuItem<DateFilterOptionModel>(
                          value: value,
                          child: Text(
                            value.label,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xff6A6A6A),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) async {
                        if (value != null) {
                          if (value == DateFilterOptionModel.custom) {
                            DateTimeRange? result = await showDateRangePicker(
                              barrierColor: Colors.white,
                              context: context,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              initialDateRange: selectedRange,
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData(
                                    brightness: Brightness.light,
                                    primaryColor: Colors.blue,
                                    colorScheme: const ColorScheme.light(
                                      primary: Colors.blue,
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Colors.black,
                                    ),
                                    dialogTheme: DialogThemeData(
                                      backgroundColor: Colors.white,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (result != null) {
                              setState(() {
                                selectedDate = DateFilterOptionModel.custom;
                                selectedRange = result;
                              });
                              _loadEarningsData();
                            }
                          } else {
                            setState(() {
                              selectedRange = null;
                              selectedDate = value;
                            });
                            _loadEarningsData();
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                  color: Color(0xffE9E9E9),
                  initialValue: value,
                  onSelected: (val) {
                    value = val;
                    setState(() {});
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'All', child: Text('All')),
                    PopupMenuItem(value: 'Completed', child: Text('Completed')),
                    PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9E9E9),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset("assets/images/Vector.png"),
                  ),
                ),
            ],
          ),
        ),

        SizedBox(height: 1.h),
        Divider(color: Color(0xFFEEEEEE), height: 1),

        // Content with FutureStateListenableBuilder
        FutureStateListenableBuilder<MyActivityState, void>(
          key: filterKey,
          future: () => _getEarningsDataForType(typeFilter),
          loaderBuilder: (context, state, child) {
            return Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Loadder(),
            );
          },
          failureBuilder: (context, state, errorMsg, reload, child) {
            return SizedBox(
              width: double.infinity,
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('No Data Found'),
                    SizedBox(height: 2.h),
                    ElevatedButton(
                      onPressed: () {
                        _loadEarningsDataForType(typeFilter);
                      },
                      child: Text("Retry"),
                    ),
                  ],
                ),
              ),
            );
          },
          successBuilder: (context, state, value, reload, child) {
            // Improved filtering logic for the hire vehicle tab
            final List<EarningModel> earnings;

            if (state.earnings == null || state.earnings!.isEmpty) {
              earnings = [];
            } else if (typeFilter == null) {
              // All tab - show everything
              earnings = state.earnings!;
            } else if (typeFilter == "RIDE") {
              // Rides tab - show only RIDE type
              earnings = state.earnings!
                  .where(
                    (e) =>
                        e.rideType == null ||
                        e.rideType?.toUpperCase() == "RIDE",
                  )
                  .toList();
            } else if (typeFilter == "RENTAL") {
              // Hire Vehicle tab - show only RENTAL type
              earnings = state.earnings!
                  .where(
                    (e) =>
                        e.rideType?.toUpperCase() == "RENTAL" ||
                        e.rideType?.toUpperCase() == "HIRE" ||
                        e.vehicleType.toUpperCase().contains("RENTAL"),
                  )
                  .toList();

              // Debug logs to see what types we're dealing with
              print(
                "==== Available ride types: ${state.earnings!.map((e) => e.rideType).toSet()}",
              );
              print(
                "==== Available vehicle types: ${state.earnings!.map((e) => e.vehicleType).toSet()}",
              );
              print(
                "==== Filtered ${earnings.length} items for Hire Vehicle tab",
              );
            } else {
              earnings = [];
            }

            if (earnings.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Text(
                    typeFilter == null
                        ? 'No activities found for the selected period.'
                        : typeFilter == "RIDE"
                        ? 'No rides found for the selected period.'
                        : 'No vehicle rentals found for the selected period.',
                  ),
                ),
              );
            }

            return Column(
              children: [
                SizedBox(height: 1.h),
                ...List.generate(earnings.length, (e) {
                  var card = earnings[e];
                  return _buildActivityItem(
                    model: card,
                    time: "${card.durationMins}",
                    date: card.status.trim() == "Cancelled"
                        ? formatCompletedAt(card.cancelledAt)
                        : formatCompletedAt(card.completedAt),
                    startLocation: card.coordinates.isNotEmpty
                        ? card.coordinates.first.address
                        : "",
                    endLocation: card.coordinates.length >= 2
                        ? card.coordinates.last.address
                        : "",
                    status: card.status.trim(),
                    amount: double.parse(
                      ((card.totalFare ?? 0).toDouble()).toStringAsFixed(2),
                    ),

                    isOngoing: card.status == "Ongoing" ? true : false,
                    vehicleType: "${card.vehicleType}",
                  );
                }),
                
                // Add a loading indicator for pagination
                if (state.hasMoreData)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: state.isLoadingMore
                          ? CircularProgressIndicator()
                          : TextButton(
                              onPressed: () {
                                _loadMoreEarningsData(typeFilter);
                              },
                              child: Text('Load More'),
                            ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // Add a scroll controller for infinite scrolling
  final ScrollController _scrollController = ScrollController();

  // @override
  // void initState() {
  //   super.initState();
  //   _tabController = TabController(length: 3, vsync: this);

  //   // Add listener to tab changes
  //   _tabController.addListener(_handleTabChange);

  //   // Add scroll listener for pagination
  //   _scrollController.addListener(_scrollListener);

  //   // Load initial data
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     _loadEarningsData();
  //   });
  // }

  // @override
  // void dispose() {
  //   _tabController.removeListener(_handleTabChange);
  //   _scrollController.removeListener(_scrollListener);
  //   _scrollController.dispose();
  //   _tabController.dispose();
  //   super.dispose();
  // }

  // Scroll listener for infinite scrolling
  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 && 
        !context.read<MyActivityState>().isLoadingMore &&
        context.read<MyActivityState>().hasMoreData) {
      _loadMoreEarningsData(_getCurrentTypeFilter());
    }
  }

  // Method to load more data
  void _loadMoreEarningsData(String? typeFilter) {
    final state = context.read<MyActivityState>();
    
    DateTime? fromDate;
    DateTime? toDate;
    
    if (selectedRange != null) {
      fromDate = selectedRange!.start;
      toDate = selectedRange!.end;
    } else {
      fromDate = selectedDate.from;
      toDate = selectedDate.to;
    }
    
    final statusFilter = value == "All" ? null : value;
    
    setState(() {});
    
    state.loadMoreEarnings(
      fromDate: fromDate,
      toDate: toDate,
      status: statusFilter,
      type: typeFilter,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        leadingWidth: 18.w,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          'My Activity',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 23,
            height: 1.4,
            color: Color(0xFF212121),
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
              ),
            ),
            child: TabBar(
              tabAlignment: TabAlignment.start,
              controller: _tabController,
              isScrollable: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),

              // Unselected tabs style
              unselectedLabelColor: Color(0xFF212121),
              unselectedLabelStyle: const TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 13 / 14,
                letterSpacing: 0,
              ),

              // Selected tab style
              labelColor: Color(0xFFBFFA39),
              labelStyle: TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 13 / 14,
              ),

              // Custom indicator
              indicator: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
              indicatorSize: TabBarIndicatorSize.tab,

              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Rides'),
                Tab(text: 'Hire Vehicle'),
              ],
            ),
          ),

          // Expanded content area with TabBarView
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: All Activities
                _buildTabContent(null),

                // Tab 2: Rides Only
                _buildTabContent("RIDE"),

                // Tab 3: Hire Vehicle Only
                _buildTabContent("RENTAL"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // // Helper method to build tab content with appropriate type filter
  // Widget _buildTabContent(String? typeFilter) {
  //   // Get key for FutureBuilder based on all filters and type
  //   final filterKey = ValueKey(
  //     '${typeFilter ?? "all"}_${selectedDate.name}_${value}_${selectedRange?.start}_${selectedRange?.end}',
  //   );

  //   return ListView(
  //     shrinkWrap: true,
  //     controller: _scrollController, // Add a scroll controller for detecting scroll position
  //     children: [
  //       SizedBox(height: 2.h),

  //       // Filter Row
  //       Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 16),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             // Date filter dropdown
  //             Container(
  //               width: 148,
  //               height: 32,
  //               padding: const EdgeInsets.symmetric(horizontal: 10),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(61),
  //                 border: Border.all(color: const Color(0xffE9E9E9), width: 1),
  //               ),
  //               child: Row(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   const Icon(
  //                     Icons.calendar_month_outlined,
  //                     color: Color(0xff6A6A6A),
  //                     size: 16,
  //                   ),
  //                   const SizedBox(width: 7),
  //                   DropdownButton<DateFilterOptionModel>(
  //                     icon: const Icon(
  //                       Icons.keyboard_arrow_down_sharp,
  //                       color: Color(0xff6A6A6A),
  //                       size: 16,
  //                     ),
  //                     value: selectedDate,
  //                     isDense: true,
  //                     dropdownColor: Colors.white,
  //                     underline: const SizedBox(),
  //                     items: DateFilterOptionModel.allOptions.map((value) {
  //                       return DropdownMenuItem<DateFilterOptionModel>(
  //                         value: value,
  //                         child: Text(
  //                           value.label,
  //                           style: const TextStyle(
  //                             fontSize: 12,
  //                             color: Color(0xff6A6A6A),
  //                           ),
  //                         ),
  //                       );
  //                     }).toList(),
  //                     onChanged: (value) async {
  //                       if (value != null) {
  //                         if (value == DateFilterOptionModel.custom) {
  //                           DateTimeRange? result = await showDateRangePicker(
  //                             barrierColor: Colors.white,
  //                             context: context,
  //                             firstDate: DateTime(2000),
  //                             lastDate: DateTime(2100),
  //                             initialDateRange: selectedRange,
  //                             builder: (context, child) {
  //                               return Theme(
  //                                 data: ThemeData(
  //                                   brightness: Brightness.light,
  //                                   primaryColor: Colors.blue,
  //                                   colorScheme: const ColorScheme.light(
  //                                     primary: Colors.blue,
  //                                     onPrimary: Colors.white,
  //                                     surface: Colors.white,
  //                                     onSurface: Colors.black,
  //                                   ),
  //                                   dialogTheme: DialogThemeData(
  //                                     backgroundColor: Colors.white,
  //                                   ),
  //                                 ),
  //                                 child: child!,
  //                               );
  //                             },
  //                           );
  //                           if (result != null) {
  //                             setState(() {
  //                               selectedDate = DateFilterOptionModel.custom;
  //                               selectedRange = result;
  //                             });
  //                             _loadEarningsData();
  //                           }
  //                         } else {
  //                           setState(() {
  //                             selectedRange = null;
  //                             selectedDate = value;
  //                           });
  //                           _loadEarningsData();
  //                         }
  //                       }
  //                     },
  //                   ),
  //                 ],
  //               ),
  //             ),

  //             PopupMenuButton<String>(
  //                 color: Color(0xffE9E9E9),
  //                 initialValue: value,
  //                 onSelected: (val) {
  //                   value = val;
  //                   setState(() {});
  //                 },
  //                 itemBuilder: (context) => [
  //                   PopupMenuItem(value: 'All', child: Text('All')),
  //                   PopupMenuItem(value: 'Completed', child: Text('Completed')),
  //                   PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
  //                 ],
  //                 child: Container(
  //                   padding: const EdgeInsets.all(14),
  //                   decoration: const BoxDecoration(
  //                     color: Color(0xFFE9E9E9),
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: Image.asset("assets/images/Vector.png"),
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ),

  //       SizedBox(height: 2.h),
  //       Divider(color: Color(0xFFEEEEEE), height: 1),

  //       // Content with FutureStateListenableBuilder
  //       FutureStateListenableBuilder<MyActivityState, void>(
  //         key: filterKey,
  //         future: () => _getEarningsDataForType(typeFilter),
  //         loaderBuilder: (context, state, child) {
  //           return Padding(
  //             padding: EdgeInsets.only(top: 4.h),
  //             child: Loadder(),
  //           );
  //         },
  //         failureBuilder: (context, state, errorMsg, reload, child) {
  //           return SizedBox(
  //             width: double.infinity,
  //             child: Center(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Text('No Data Found'),
  //                   SizedBox(height: 2.h),
  //                   ElevatedButton(
  //                     onPressed: () {
  //                       _loadEarningsDataForType(typeFilter);
  //                     },
  //                     child: Text("Retry"),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //         successBuilder: (context, state, value, reload, child) {
  //           // Improved filtering logic for the hire vehicle tab
  //           final List<EarningModel> earnings;

  //           if (state.earnings == null || state.earnings!.isEmpty) {
  //             earnings = [];
  //           } else if (typeFilter == null) {
  //             // All tab - show everything
  //             earnings = state.earnings!;
  //           } else if (typeFilter == "RIDE") {
  //             // Rides tab - show only RIDE type
  //             earnings = state.earnings!
  //                 .where(
  //                   (e) =>
  //                       e.rideType == null ||
  //                       e.rideType?.toUpperCase() == "RIDE",
  //                 )
  //                 .toList();
  //           } else if (typeFilter == "RENTAL") {
  //             // Hire Vehicle tab - show only RENTAL type
  //             earnings = state.earnings!
  //                 .where(
  //                   (e) =>
  //                       e.rideType?.toUpperCase() == "RENTAL" ||
  //                       e.rideType?.toUpperCase() == "HIRE" ||
  //                       e.vehicleType.toUpperCase().contains("RENTAL"),
  //                 )
  //                 .toList();

  //             // Debug logs to see what types we're dealing with
  //             print(
  //               "==== Available ride types: ${state.earnings!.map((e) => e.rideType).toSet()}",
  //             );
  //             print(
  //               "==== Available vehicle types: ${state.earnings!.map((e) => e.vehicleType).toSet()}",
  //             );
  //             print(
  //               "==== Filtered ${earnings.length} items for Hire Vehicle tab",
  //             );
  //           } else {
  //             earnings = [];
  //           }

  //           if (earnings.isEmpty) {
  //             return Center(
  //               child: Padding(
  //                 padding: EdgeInsets.only(top: 4.h),
  //                 child: Text(
  //                   typeFilter == null
  //                       ? 'No activities found for the selected period.'
  //                       : typeFilter == "RIDE"
  //                       ? 'No rides found for the selected period.'
  //                       : 'No vehicle rentals found for the selected period.',
  //                 ),
  //               ),
  //             );
  //           }

  //           return Column(
  //             children: [
  //               SizedBox(height: 1.h),
  //               ...List.generate(earnings.length, (e) {
  //                 var card = earnings[e];
  //                 return _buildActivityItem(
  //                   model: card,
  //                   time: "${card.durationMins}",
  //                   date: card.status.trim() == "Cancelled"
  //                       ? formatCompletedAt(card.cancelledAt)
  //                       : formatCompletedAt(card.completedAt),
  //                   startLocation: card.coordinates.isNotEmpty
  //                       ? card.coordinates.first.address
  //                       : "",
  //                   endLocation: card.coordinates.length >= 2
  //                       ? card.coordinates.last.address
  //                       : "",
  //                   status: card.status.trim(),
  //                   amount: double.parse(
  //                     ((card.totalFare ?? 0).toDouble()).toStringAsFixed(2),
  //                   ),

  //                   isOngoing: card.status == "Ongoing" ? true : false,
  //                   vehicleType: "${card.vehicleType}",
  //                 );
  //               }),
                
  //               // Add a loading indicator for pagination
  //               if (state.hasMoreData)
  //                 Padding(
  //                   padding: EdgeInsets.symmetric(vertical: 16.0),
  //                   child: Center(
  //                     child: state.isLoadingMore
  //                         ? CircularProgressIndicator()
  //                         : TextButton(
  //                             onPressed: () {
  //                               _loadMoreEarningsData(typeFilter);
  //                             },
  //                             child: Text('Load More'),
  //                           ),
  //                   ),
  //                 ),
  //             ],
  //           );
  //         },
  //       ),
  //     ],
  //   );
  // }

  // Load earnings data for a specific type
  void _loadEarningsDataForType(String? typeFilter) {
    final state = context.read<MyActivityState>();

    // Calculate date range based on selected filter
    DateTime? fromDate;
    DateTime? toDate;

    if (selectedRange != null) {
      fromDate = selectedRange!.start;
      toDate = selectedRange!.end;
    } else {
      fromDate = selectedDate.from;
      toDate = selectedDate.to;
    }

    final statusFilter = value == "All" ? null : value;

    print(
      "===Calling API with fromDate: $fromDate, toDate: $toDate, status: $statusFilter, type: $typeFilter",
    );

    setState(() {});

    state.getEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: statusFilter,
      type: typeFilter,
    );
  }

  // Get earnings data for a specific type
  Future<ApiResponse<void>> _getEarningsDataForType(String? typeFilter) async {
    final state = context.read<MyActivityState>();

    DateTime? fromDate;
    DateTime? toDate;

    if (selectedRange != null) {
      fromDate = selectedRange!.start;
      toDate = selectedRange!.end;
    } else {
      fromDate = selectedDate.from;
      toDate = selectedDate.to;
    }

    final statusFilter = value == "All" ? null : value;

    return await state.getEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: statusFilter,
      type: typeFilter,
    );
  }
}
