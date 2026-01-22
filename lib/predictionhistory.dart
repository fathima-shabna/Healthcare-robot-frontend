import 'dart:developer';

import 'package:carepulseapp/login.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:carepulseapp/loginApi.dart';

class PredictionHistoryPage extends StatefulWidget {
  const PredictionHistoryPage({Key? key}) : super(key: key);

  @override
  State<PredictionHistoryPage> createState() => _PredictionHistoryPageState();
}

class _PredictionHistoryPageState extends State<PredictionHistoryPage> {
  final Dio _dio = Dio();
  bool isLoading = true;
  List<dynamic> history = [];
  String? error;

  @override
  void initState() {
    super.initState();
    fetchPredictionHistory();
  }

  Future<void> fetchPredictionHistory() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final response = await _dio.get(
        "$baseUrl/api/prediction-history/$lid/",
      );
      log(response.data.toString());
      if (response.statusCode == 200) {
        setState(() {
          // Some APIs may return the results as 'prediction_history', others as top-level list
          history = response.data['prediction_history'] ?? response.data['results'] ?? response.data ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          error = 'Failed to load prediction history';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction History'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: isLoading ? null : fetchPredictionHistory,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
              : history.isEmpty
                  ? const Center(child: Text("No prediction history found."))
                  : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final item = history[index];
                        final id = item['id']?.toString() ?? '';
                        final userId = item['userid']?.toString() ?? '';
                        final result = item['result']?.toString() ?? '';
                        final createdAt = item['createdAt']?.toString() ?? item['created_at']?.toString();

                        // Prepare all relevant fields to show (if they exist)
                        final fieldsToShow = <MapEntry<String, dynamic>>[];
                        for (var key in [
                          'Fasting_Blood_Sugar',
                          'Post_Prandial_Blood_Sugar',
                          'Fasting_Lipid_Profile',
                          'S_Total_Cholesterol',
                          'S_Triglycerides',
                          'HDL_Cholesterol',
                          'LDL_Cholesterol',
                          'VLDL_Cholesterol',
                          'Blood_Urea',
                          'S_Creatinine',
                          'S_Uric_Acid',
                          'Blood_Urea_Nitrogen',
                          'TSH',
                        ]) {
                          if (item.containsKey(key)) {
                            fieldsToShow.add(MapEntry(key, item[key]));
                          }
                        }

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          color: index % 2 == 0 ? Colors.teal[50] : Colors.white,
                          child: ExpansionTile(
                            leading: const Icon(Icons.history, color: Colors.teal),
                            title: Text(
                              'Prediction Result',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: createdAt != null && createdAt != 'null'
                                ? Text(
                                    'Created: ${_formatDateTime(createdAt)}',
                                    style: const TextStyle(fontSize: 13),
                                  )
                                : null,
                            children: [
                              if (result.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Text(
                                    result,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              if (fieldsToShow.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 18, right: 18, bottom: 8),
                                  child: Table(
                                    columnWidths: const {
                                      0: IntrinsicColumnWidth(),
                                      1: FlexColumnWidth(),
                                    },
                                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                    children: fieldsToShow.map((entry) {
                                      return TableRow(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 4),
                                            child: Text(
                                              _friendlyFieldName(entry.key),
                                              style: const TextStyle(
                                                  fontSize: 13, color: Colors.teal, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 4),
                                            child: Text(
                                              entry.value != null ? entry.value.toString() : "N/A",
                                              style: const TextStyle(fontSize: 13),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              // Optionally show id and user
                              // Padding(
                              //   padding: const EdgeInsets.only(left: 18, bottom: 8, right: 18),
                              //   child: Row(
                              //     children: [
                              //       if (id.isNotEmpty)
                              //         Text(
                              //           "ID: $id",
                              //           style: const TextStyle(fontSize: 12, color: Colors.grey),
                              //         ),
                              //       if (userId.isNotEmpty)
                              //         Padding(
                              //           padding: const EdgeInsets.only(left: 10.0),
                              //           child: Text(
                              //             "User: $userId",
                              //             style: const TextStyle(fontSize: 12, color: Colors.grey),
                              //           ),
                              //         ),
                              //     ],
                              //   ),
                              // )
                            ],
                          ),
                        );
                      },
                    ),
    );
  }

  String _formatDateTime(String? dateString) {
    if (dateString == null || dateString == 'null') return 'N/A';
    try {
      final dt = DateTime.parse(dateString);
      return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return dateString!;
    }
  }

  String _friendlyFieldName(String key) {
    // Convert field keys to more readable form
    switch (key) {
      case "Fasting_Blood_Sugar":
        return "Fasting Blood Sugar";
      case "Post_Prandial_Blood_Sugar":
        return "Post-Prandial Blood Sugar";
      case "Fasting_Lipid_Profile":
        return "Fasting Lipid Profile";
      case "S_Total_Cholesterol":
        return "Total Cholesterol";
      case "S_Triglycerides":
        return "Triglycerides";
      case "HDL_Cholesterol":
        return "HDL Cholesterol";
      case "LDL_Cholesterol":
        return "LDL Cholesterol";
      case "VLDL_Cholesterol":
        return "VLDL Cholesterol";
      case "Blood_Urea":
        return "Blood Urea";
      case "S_Creatinine":
        return "Serum Creatinine";
      case "S_Uric_Acid":
        return "Serum Uric Acid";
      case "Blood_Urea_Nitrogen":
        return "Blood Urea Nitrogen";
      case "TSH":
        return "TSH";
      default:
        // fallback for unknowns
        return key.replaceAll('_', ' ');
    }
  }
}
