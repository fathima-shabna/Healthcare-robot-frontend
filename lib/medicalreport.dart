import 'package:carepulseapp/dietplan.dart';
import 'package:carepulseapp/login.dart';
import 'package:carepulseapp/loginApi.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class MedicalReportPage extends StatefulWidget {
  const MedicalReportPage({super.key});

  @override
  State<MedicalReportPage> createState() => _MedicalReportPageState();
}

class _MedicalReportPageState extends State<MedicalReportPage> {
  final _formKey = GlobalKey<FormState>();

  final fastingBloodSugarController = TextEditingController();
  final postPrandialBloodSugarController = TextEditingController();
  final fastingLipidProfileController = TextEditingController();
  final totalCholesterolController = TextEditingController();
  final triglyceridesController = TextEditingController();
  final hdlController = TextEditingController();
  final ldlController = TextEditingController();
  final vldlController = TextEditingController();
  final bloodUreaController = TextEditingController();
  final creatinineController = TextEditingController();
  final uricAcidController = TextEditingController();
  final bunController = TextEditingController();
  final tshController = TextEditingController();

  String? _predictionResult;
  bool _isLoading = false;

  Future<void> submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _predictionResult = null;
    });

    try {
      final dio = Dio();
      final response = await dio.post(
        '$baseUrl/DiseasePredictionApi/$lid',
        data: {
          "Fasting_Blood_Sugar": fastingBloodSugarController.text,
          "Post_Prandial_Blood_Sugar": postPrandialBloodSugarController.text,
          "Fasting_Lipid_Profile": fastingLipidProfileController.text,
          "S_Total_Cholesterol": totalCholesterolController.text,
          "S_Triglycerides": triglyceridesController.text,
          "HDL_Cholesterol": hdlController.text,
          "LDL_Cholesterol": ldlController.text,
          "VLDL_Cholesterol": vldlController.text,
          "Blood_Urea": bloodUreaController.text,
          "S_Creatinine": creatinineController.text,
          "S_Uric_Acid": uricAcidController.text,
          "Blood_Urea_Nitrogen": bunController.text,
          "TSH": tshController.text,
        },
      );
      String result = response.data['prediction'] ?? "No prediction available";

      setState(() {
        _predictionResult = result;
      });
    } catch (e) {
      setState(() {
        _predictionResult = "❌ Error submitting report";
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildNumberField(String label, TextEditingController controller, IconData iconData, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.13),
              Colors.white.withOpacity(0.77),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: color.withOpacity(0.18), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.14),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(iconData, color: color.withOpacity(0.8)),
            labelText: label,
            floatingLabelStyle: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 15.3),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          ),
          style: const TextStyle(fontSize: 16),
          keyboardType: TextInputType.number,
          validator: (value) =>
              value == null || value.isEmpty ? "Enter $label" : null,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _fields {
    return [
      {
        "label": "Fasting Blood Sugar",
        "controller": fastingBloodSugarController,
        "icon": Icons.water_drop,
        "color": Colors.teal,
      },
      {
        "label": "Post Prandial Blood Sugar",
        "controller": postPrandialBloodSugarController,
        "icon": Icons.bloodtype,
        "color": Colors.blueAccent,
      },
      {
        "label": "Fasting Lipid Profile",
        "controller": fastingLipidProfileController,
        "icon": Icons.bubble_chart,
        "color": Colors.amber,
      },
      {
        "label": "Total Cholesterol",
        "controller": totalCholesterolController,
        "icon": Icons.circle,
        "color": Colors.deepPurple,
      },
      {
        "label": "Triglycerides",
        "controller": triglyceridesController,
        "icon": Icons.science_outlined,
        "color": Colors.redAccent,
      },
      {
        "label": "HDL Cholesterol",
        "controller": hdlController,
        "icon": Icons.favorite_border,
        "color": Colors.pink,
      },
      {
        "label": "LDL Cholesterol",
        "controller": ldlController,
        "icon": Icons.local_hospital,
        "color": Colors.orangeAccent,
      },
      {
        "label": "VLDL Cholesterol",
        "controller": vldlController,
        "icon": Icons.local_pharmacy,
        "color": Colors.green,
      },
      {
        "label": "Blood Urea",
        "controller": bloodUreaController,
        "icon": Icons.auto_awesome_motion,
        "color": Colors.indigo,
      },
      {
        "label": "Creatinine",
        "controller": creatinineController,
        "icon": Icons.invert_colors,
        "color": Colors.cyan,
      },
      {
        "label": "Uric Acid",
        "controller": uricAcidController,
        "icon": Icons.opacity,
        "color": Colors.deepOrange,
      },
      {
        "label": "BUN",
        "controller": bunController,
        "icon": Icons.bubble_chart_outlined,
        "color": Colors.lime,
      },
      {
        "label": "TSH",
        "controller": tshController,
        "icon": Icons.format_list_numbered,
        "color": Colors.teal,
      }
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFD),
      appBar: AppBar(
        leading: const BackButton(color: Colors.white),
        title: const Text("Medical Lab Report"),
        centerTitle: true,
        backgroundColor: const Color(0xFF00BFA5),
        elevation: 3,
        shadowColor: Colors.teal.withOpacity(0.12),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 36, left: 10, right: 10),
          child: Container(
            constraints: BoxConstraints(maxWidth: isWide ? 600 : double.infinity),
            child: Column(
              children: [
                // Stylish header card
                Card(
                  color: Colors.teal[50]?.withOpacity(0.93),
                  elevation: 6,
                  margin: const EdgeInsets.only(top: 0, bottom: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00BFA5), Color(0xFF0575E6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.tealAccent.withOpacity(0.12),
                                  blurRadius: 15)
                            ],
                          ),
                          width: 58,
                          height: 58,
                          child: const Icon(Icons.monitor_heart, color: Colors.white, size: 34),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Enter Your Blood Report",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[800],
                              fontSize: 21.2,
                              letterSpacing: 0.2),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          "Input your lab measures below to get a personalized analysis and prediction.",
                          style: TextStyle(
                            color: Colors.teal[700]?.withOpacity(0.8),
                            fontSize: 15.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                // The main Form Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 26),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Split fields in two columns on wide screens, one on mobile
                          LayoutBuilder(builder: (context, constraints) {
                            bool useGrid = constraints.maxWidth > 500;
                            if (useGrid) {
                              // Two column grid for wide screens
                              return GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 4,
                                childAspectRatio: 2.8,
                                physics: const NeverScrollableScrollPhysics(),
                                children: _fields.map((field) => _buildNumberField(
                                  field["label"],
                                  field["controller"],
                                  field["icon"],
                                  field["color"],
                                )).toList(),
                              );
                            } else {
                              // Single column for mobile
                              return Column(
                                children: _fields
                                    .map((field) => _buildNumberField(
                                          field["label"],
                                          field["controller"],
                                          field["icon"],
                                          field["color"],
                                        ))
                                    .toList(),
                              );
                            }
                          }),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.analytics_outlined, color: Colors.white),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00BFA5),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                elevation: 2,
                                shadowColor: Colors.tealAccent.withOpacity(0.10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15)),
                              ),
                              onPressed: _isLoading ? null : submitReport,
                              label: _isLoading
                                  ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                                  : const Text(
                                "Analyze & Predict",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          if (_predictionResult != null)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                              margin: const EdgeInsets.only(bottom: 16, top: 5),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.teal[100]!,
                                    Colors.teal[50]!,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.teal[100]!.withOpacity(0.16),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_predictionResult!.startsWith("❌"))
                                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 26)
                                  else
                                    const Icon(Icons.verified_user_rounded, color: Colors.teal, size: 26),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Text(
                                      "Result: $_predictionResult",
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.bold,
                                        color: _predictionResult!.startsWith("❌")
                                            ? Colors.redAccent
                                            : Colors.teal[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_predictionResult != null && !_predictionResult!.startsWith("❌"))
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.restaurant_menu),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF00BFA5),
                                  side: const BorderSide(color: Color(0xFF00BFA5), width: 1.5),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => DietPlanPage(
                                            predictionResult:
                                            _predictionResult ?? "No prediction available")),
                                  );
                                },
                                label: const Text("Generate Diet Plan",
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
