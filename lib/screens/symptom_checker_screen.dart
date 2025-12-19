import 'package:flutter/material.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  _SymptomCheckerScreenState createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  List<String> symptoms = [
    'Fever',
    'Cough',
    'Sore Throat',
    'Headache',
    'Fatigue',
    'Shortness of breath',
    'Chest pain',
    'Nausea',
    'Dizziness'
  ];
  List<String> selectedSymptoms = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1419),
        title: const Text('Symptom Checker', style: TextStyle(color: Colors.white)),
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select your symptoms:",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: symptoms
                    .map((symptom) => CheckboxListTile(
                          activeColor: Colors.blue,
                          title: Text(symptom,
                              style: const TextStyle(color: Colors.white)),
                          value: selectedSymptoms.contains(symptom),
                          onChanged: (isChecked) {
                            setState(() {
                              isChecked == true
                                  ? selectedSymptoms.add(symptom)
                                  : selectedSymptoms.remove(symptom);
                            });
                          },
                        ))
                    .toList(),
              ),
            ),
            if (selectedSymptoms.isNotEmpty)
              ElevatedButton(
                child: const Text('Get Assessment'),
                onPressed: () {
                  String assessment = _getAssessment(selectedSymptoms);
                  showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                            backgroundColor: const Color(0xFF1A1F26),
                            content: Text(
                              assessment,
                              style: const TextStyle(color: Colors.white),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK',
                                    style: TextStyle(color: Colors.blue)),
                              ),
                            ],
                          ));
                },
              ),
          ],
        ),
      ),
    );
  }

  String _getAssessment(List<String> selected) {
    if (selected.contains("Shortness of breath") ||
        selected.contains("Chest pain")) {
      return "Warning: Severe symptoms detected! Please seek medical attention immediately.";
    }
    if (selected.length >= 3) {
      return "Your symptoms may warrant a checkup in the next few days. Monitor your condition.";
    }
    return "Your symptoms appear mild. Rest and stay hydrated. If things worsen, consult a doctor.";
  }
}
