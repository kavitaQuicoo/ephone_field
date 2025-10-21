
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/earnings_data_model.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/earnings_item_model.dart';

import 'package:sizer/sizer.dart';
class EarningsBreakdownBarChart extends StatelessWidget {
  final List<PeriodicDataModel> periodicData;

  // final List<Map<String, dynamic>> periodicData = [
  //   {"date": "2025-08-01", "ride": 25, "delivery": 6, "tips": 2, "tolls": 1.5},
  //   {"date": "2025-08-02", "ride": 40, "delivery": 10, "tips": 3, "tolls": 2},
  //   {
  //     "date": "2025-08-03",
  //     "ride": 30,
  //     "delivery": 8,
  //     "tips": 1.5,
  //     "tolls": 2.25,
  //   },
  //   {
  //     "date": "2025-08-11",
  //     "ride": 80,
  //     "delivery": 10,
  //     "tips": 3,
  //     "tolls": 2.35,
  //   },
  // ];

  double getOverallMaxValue() {
    double maxVal = 0;

    for (var data in periodicData) {
      final values = [
        data.ride.toDouble(),
        data.delivery.toDouble(),
        data.tips,
        data.tolls,
      ];

      final localMax = values.reduce((a, b) => a > b ? a : b);

      if (localMax > maxVal) {
        maxVal = localMax;
      }
    }

    return maxVal;
  }

  const EarningsBreakdownBarChart(this.periodicData, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      //color: Colors.amber,
      height: 30.h,
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RotatedBox(quarterTurns: -1, child: Text("In Dollars")),
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: getOverallMaxValue(),
                barGroups: _generateBarGroups(),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(reservedSize: 44, showTitles: true),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        int index = value.toInt();
                        if (index >= 0 && index < periodicData.length) {
                          DateTime date = DateTime.parse(
                            periodicData[index].date,
                          );

                          String formatted = DateFormat(
                            'dd MMM E',
                            'en_US',
                          ).format(date);

                          return SizedBox(
                            // padding: EdgeInsets.only(top: 3),
                            width: 14.w,
                            child: Text(
                              formatted,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                height: 1.25, // 125% line height
                                color: Color(0xFF6A6A6A),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Text('');
                      },
                      reservedSize: 32,
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: false),
                groupsSpace: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _generateBarGroups() {
    return List.generate(periodicData.length, (index) {
      var day = periodicData[index];
      return BarChartGroupData(
        x: index,
        barRods: [
          if (day.ride != 0)
            BarChartRodData(
              toY: (day.ride).toDouble(),
              color: EarningItemModel.ride.color,
              width: 8,
              borderRadius: BorderRadius.circular(0),
            ),
          if (day.delivery != 0)
            BarChartRodData(
              toY: (day.delivery).toDouble(),
              color: EarningItemModel.delivery.color,
              width: 8,
              borderRadius: BorderRadius.circular(0),
            ),
          if (day.tips != 0)
            BarChartRodData(
              toY: (day.tips).toDouble(),
              color: EarningItemModel.tips.color,
              width: 8,
              borderRadius: BorderRadius.circular(0),
            ),
          if (day.tolls != 0)
            BarChartRodData(
              toY: (day.tolls).toDouble(),
              color: EarningItemModel.toll.color,
              width: 8,
              borderRadius: BorderRadius.circular(0),
            ),
        ],
        barsSpace: 4, // space between bars in group
      );
    });
    // return periodicData.map((entry) {
    //   int index = entry.key;
    //   Map<String, dynamic> day = entry.value;

    //   return BarChartGroupData(
    //     x: index,
    //     barRods: [
    //       BarChartRodData(
    //         toY: (entry.ride ?? 0).toDouble(),
    //         color: EarningItemModel.ride.color,
    //         width: 8,
    //         borderRadius: BorderRadius.circular(0),
    //       ),
    //       BarChartRodData(
    //         toY: (day['delivery'] ?? 0).toDouble(),
    //         color: EarningItemModel.delivery.color,
    //         width: 8,
    //         borderRadius: BorderRadius.circular(0),
    //       ),
    //       BarChartRodData(
    //         toY: (day['tips'] ?? 0).toDouble(),
    //         color: EarningItemModel.tips.color,
    //         width: 8,
    //         borderRadius: BorderRadius.circular(0),
    //       ),
    //       BarChartRodData(
    //         toY: (day['tolls'] ?? 0).toDouble(),
    //         color: EarningItemModel.toll.color,
    //         width: 8,
    //         borderRadius: BorderRadius.circular(0),
    //       ),
    //     ],
    //     barsSpace: 4, // space between bars in group
    //   );
    // }).toList();
  }
}
