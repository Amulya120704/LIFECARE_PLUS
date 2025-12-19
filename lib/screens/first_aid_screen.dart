import 'package:flutter/material.dart';

class FirstAidScreen extends StatelessWidget {
  final List<Map<String, dynamic>> firstAidItems = [
    {
      'title': 'Cuts',
      'subtitle': 'Minor cuts and scrapes',
      'icon': Icons.content_cut,
      'color': Colors.blue,
      'treatment': [
        'Clean the wound with soap and water',
        'Apply antiseptic',
        'Cover with a sterile bandage',
        'Change bandage daily',
        'Seek medical help if bleeding does not stop',
      ],
    },
    {
      'title': 'Burns',
      'subtitle': 'First and second-degree burns',
      'icon': Icons.local_fire_department,
      'color': Colors.orange,
      'treatment': [
        'Remove from heat source',
        'Cool with running water for 20 minutes',
        'Do not apply ice directly',
        'Cover with sterile gauze',
        'Seek medical attention for severe burns',
      ],
    },
    {
      'title': 'Sprains',
      'subtitle': 'Twisted ankles and wrists',
      'icon': Icons.healing,
      'color': Colors.green,
      'treatment': [
        'Rest the injured area',
        'Apply ice for 15-20 minutes',
        'Compress with elastic bandage',
        'Elevate the area',
        'Take pain relievers if needed',
      ],
    },
    {
      'title': 'Choking',
      'subtitle': 'Choking emergencies',
      'icon': Icons.warning,
      'color': Colors.red,
      'treatment': [
        'Encourage coughing',
        'Give 5 back blows',
        'Give 5 abdominal thrusts (Heimlich maneuver)',
        'Repeat until object is expelled',
        'Call emergency services if unsuccessful',
      ],
    },
  ];

  FirstAidScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F26),
        title: const Text('First Aid Guide',
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: firstAidItems.length,
        separatorBuilder: (_, __) => const Divider(color: Colors.grey),
        itemBuilder: (context, index) {
          final item = firstAidItems[index];
          return InkWell(
            onTap: () => _showFirstAidDetail(context, item),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1F26),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: item['color'].withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: item['color'].withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      item['icon'],
                      color: item['color'],
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle'],
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey,
                    size: 18,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFirstAidDetail(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(item['title'],
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: item['treatment'].map<Widget>((step) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '• $step',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
