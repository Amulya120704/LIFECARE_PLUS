import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

/// Comprehensive medical chatbot for patient-friendly health information.
class LocalChatBot {
  /// Disclaimer shown with structured medical advice responses.
  static const String _disclaimer =
      'This chatbot provides general health information only and is not a substitute for professional medical advice. Consult a doctor for diagnosis and treatment.';

  /// Structured medical knowledge base derived from JSON config.
  static final List<Map<String, dynamic>> _medicalFields = [
    {
      'field': 'General Medicine',
      'conditions': [
        {
          'name': 'Fever',
          'symptoms': [
            'high body temperature',
            'chills',
            'sweating',
            'body pain',
          ],
          'causes': [
            'infection',
            'viral illness',
            'bacterial illness',
          ],
          'general_advice': [
            'Drink plenty of fluids',
            'Take rest',
            'Monitor temperature',
            'Consult a doctor if fever lasts more than 3 days',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Cardiology',
      'conditions': [
        {
          'name': 'Chest Pain',
          'symptoms': [
            'chest tightness',
            'breathlessness',
            'sweating',
            'pain radiating to arm',
          ],
          'causes': [
            'heart problem',
            'gas',
            'muscle strain',
          ],
          'general_advice': [
            'Avoid physical exertion',
            'Sit and rest',
            'Seek medical attention immediately if pain is severe',
          ],
          'emergency': true,
        },
      ],
    },
    {
      'field': 'Neurology',
      'conditions': [
        {
          'name': 'Migraine',
          'symptoms': [
            'severe headache',
            'nausea',
            'sensitivity to light',
            'vomiting',
          ],
          'causes': [
            'stress',
            'lack of sleep',
            'hormonal changes',
          ],
          'general_advice': [
            'Rest in a dark room',
            'Stay hydrated',
            'Avoid triggers',
            'Consult a doctor if frequent',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Orthopedics',
      'conditions': [
        {
          'name': 'Back Pain',
          'symptoms': [
            'lower back pain',
            'stiffness',
            'difficulty bending',
          ],
          'causes': [
            'poor posture',
            'muscle strain',
            'injury',
          ],
          'general_advice': [
            'Maintain correct posture',
            'Avoid heavy lifting',
            'Apply warm compress',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Dermatology',
      'conditions': [
        {
          'name': 'Acne',
          'symptoms': [
            'pimples',
            'oily skin',
            'blackheads',
          ],
          'causes': [
            'hormonal changes',
            'blocked pores',
          ],
          'general_advice': [
            'Keep skin clean',
            'Avoid touching face frequently',
            'Consult dermatologist if severe',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Gastroenterology',
      'conditions': [
        {
          'name': 'Acidity',
          'symptoms': [
            'heartburn',
            'stomach pain',
            'bloating',
          ],
          'causes': [
            'spicy food',
            'stress',
            'irregular meals',
          ],
          'general_advice': [
            'Eat small meals',
            'Avoid spicy food',
            'Do not lie down immediately after eating',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Pulmonology',
      'conditions': [
        {
          'name': 'Asthma',
          'symptoms': [
            'shortness of breath',
            'wheezing',
            'chest tightness',
          ],
          'causes': [
            'allergens',
            'dust',
            'cold air',
          ],
          'general_advice': [
            'Avoid triggers',
            'Use prescribed inhaler',
            'Seek medical help if breathing worsens',
          ],
          'emergency': true,
        },
      ],
    },
    {
      'field': 'Psychiatry',
      'conditions': [
        {
          'name': 'Anxiety',
          'symptoms': [
            'restlessness',
            'rapid heartbeat',
            'excessive worry',
          ],
          'causes': [
            'stress',
            'trauma',
            'lifestyle factors',
          ],
          'general_advice': [
            'Practice relaxation techniques',
            'Maintain regular sleep',
            'Consult mental health professional if persistent',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Pediatrics',
      'conditions': [
        {
          'name': 'Cold in Children',
          'symptoms': [
            'runny nose',
            'cough',
            'mild fever',
          ],
          'causes': [
            'viral infection',
          ],
          'general_advice': [
            'Ensure hydration',
            'Give proper rest',
            'Consult pediatrician if fever increases',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Gynecology',
      'conditions': [
        {
          'name': 'Irregular Periods',
          'symptoms': [
            'missed periods',
            'heavy bleeding',
            'pain',
          ],
          'causes': [
            'hormonal imbalance',
            'stress',
            'PCOS',
          ],
          'general_advice': [
            'Maintain healthy lifestyle',
            'Track menstrual cycle',
            'Consult gynecologist',
          ],
          'emergency': false,
        },
      ],
    },
    {
      'field': 'Emergency',
      'conditions': [
        {
          'name': 'Stroke Symptoms',
          'symptoms': [
            'face drooping',
            'arm weakness',
            'speech difficulty',
          ],
          'action': 'Call emergency services immediately',
          'emergency': true,
        },
      ],
    },
  ];

  /// Try to match the user input against the structured medical fields JSON.
  /// Returns a formatted markdown answer, or null if nothing matches.
  static String? _structuredMedicalAnswer(String text) {
    final lower = text.toLowerCase();

    for (final field in _medicalFields) {
      final String fieldName = field['field'] as String;
      final List<dynamic> conditions = field['conditions'] as List<dynamic>;

      for (final rawCond in conditions) {
        final cond = rawCond as Map<String, dynamic>;
        final String name = (cond['name'] as String);
        final String nameLower = name.toLowerCase();

        final List<dynamic>? symptoms = cond['symptoms'] as List<dynamic>?;
        final List<dynamic>? causes = cond['causes'] as List<dynamic>?;
        final List<dynamic>? advice = cond['general_advice'] as List<dynamic>?;
        final String? action = cond['action'] as String?;
        final bool isEmergency = (cond['emergency'] as bool?) ?? false;

        final bool nameMatch = lower.contains(nameLower);

        // Only match on more specific symptom phrases to avoid
        // wrong matches on very generic words like "pain".
        bool symptomMatch = false;
        if (symptoms != null) {
          final symptomKeywords = symptoms
              .map((s) => (s as String).toLowerCase())
              .where((s) => s.length >= 6) // ignore very short/generic terms
              .toList();
          symptomMatch = symptomKeywords.any((s) => lower.contains(s));
        }

        if (nameMatch || symptomMatch) {
          final buffer = StringBuffer();

          buffer.writeln('**$name**  \n_Field: $fieldName');

          if (symptoms != null && symptoms.isNotEmpty) {
            buffer.writeln('\n**Common symptoms:**');
            for (final s in symptoms) {
              buffer.writeln('- $s');
            }
          }

          if (causes != null && causes.isNotEmpty) {
            buffer.writeln('\n**Possible causes:**');
            for (final c in causes) {
              buffer.writeln('- $c');
            }
          }

          if (advice != null && advice.isNotEmpty) {
            buffer.writeln('\n**General advice:**');
            for (final a in advice) {
              buffer.writeln('- $a');
            }
          }

          if (action != null && action.isNotEmpty) {
            buffer.writeln('\n**What you should do now:**');
            buffer.writeln('- $action');
          }

          if (isEmergency) {
            buffer.writeln(
                '\n> **Warning:** This condition can be an emergency. If symptoms are severe, seek urgent medical care immediately.');
          }

          buffer.writeln('\n> $_disclaimer');

          return buffer.toString();
        }
      }
    }

    return null;
  }

  static bool wantsShortAnswer(String text) {
    return text.length <= 6 ||
        ['ok', 'yes', 'no', 'fine', 'thanks', 'okay', 'good'].contains(text);
  }

  static Future<String> generateResponse(
    String userInput, {
    String? lastTopic,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final text = userInput.toLowerCase().trim();

    // Detect Follow-Up Messages
    final followUpKeywords = [
      'ok',
      'okay',
      'then',
      'what next',
      'next',
      'medicine',
      'treatment',
      'how long',
      'is it serious',
      'what should i do',
      'can i take'
    ];
    bool isFollowUp =
    followUpKeywords.any((k) => text.trim() == k);


    // For short answers that aren't follow-ups, return a marker response
    // so the hybrid system knows to use GPT instead
    if (wantsShortAnswer(text) && !isFollowUp) {
      return 'Hi there! I\'m here to help with medical questions. Could you provide more details?';
    }

    // Emergency detection - highest priority
    final emergencyKeywords = [
      'chest pain',
      'heart attack',
      'stroke',
      'difficulty breathing',
      'shortness of breath',
      'severe bleeding',
      'unconscious',
      'fainting',
      'severe headache',
      'cannot breathe',
      'severe allergic reaction',
      'poisoning',
      'overdose',
      'severe injury',
      'suicidal'
    ];
    for (final k in emergencyKeywords) {
      if (text.contains(k)) {
        return '🚨 **This could be an emergency!**\n\nPlease call 911 (or your local emergency number) immediately. Do not wait.\n\nThis assistant cannot replace emergency medical care. Get help right away!';
      }
    }

    // Try answering from structured JSON knowledge base.
    final structured = _structuredMedicalAnswer(text);
    if (structured != null) {
      return structured;
    }

    // Smart Follow-Up Logic
    if (isFollowUp && lastTopic != null && text.length <= 10) {
      return 'Based on your earlier issue with **$lastTopic**, here\'s what you should know next:\n\n'
          '• If symptoms are improving, continue home care\n'
          '• If pain lasts more than 2–3 days, see a doctor\n'
          '• Avoid self-medication beyond basic pain relief\n\n'
          'Would you like to know **medicines**, **home remedies**, or **warning signs**?';
    }

    // Common symptoms
    final symptoms = {
      'fever':
          'A fever is your body\'s way of fighting an infection. Most fevers are mild and go away on their own.\n\n**What to do:**\n- Drink plenty of water\n- Rest\n- Use fever medicine (paracetamol or ibuprofen)\n\n**When to see a doctor:**\n- Fever above 39°C (102°F)\n- Lasts more than 3 days\n- With difficulty breathing or chest pain',
      'headache':
          'Most headaches are harmless.\n\n**Quick relief:**\n- Rest in quiet, dark room\n- Drink water\n- Apply cold/warm cloth\n- Take pain medicine\n\n**See a doctor if:**\n- Sudden severe pain\n- With fever, stiff neck, or confusion\n- Happens regularly',
      'migraine':
          'Migraines are intense throbbing headaches.\n\n**What to do:**\n- Rest in dark room\n- Apply cold compress\n- Take pain relief early\n- Avoid triggers (stress, lack of sleep)\n\n**See a doctor if:**\n- Happens often\n- Pain is severe\n- Different pattern',
      'dizziness':
          'Dizziness usually goes away quickly.\n\n**What to do:**\n- Sit or lie down immediately\n- Avoid sudden movements\n- Stay still\n\n**See a doctor if:**\n- Lasts more than minutes\n- Happens often\n- With chest pain or breathing difficulty',
      'vertigo':
          'Vertigo is spinning sensation.\n\n**What to do:**\n- Lie down immediately\n- Keep eyes still\n- Avoid head movements\n- Rest\n\n**See a doctor if:**\n- Spinning lasts 1+ hour\n- With hearing loss\n- After head injury',
      'eye pain':
          'Eye pain needs attention.\n\n**What to do:**\n- Don\'t rub eyes\n- Blink slowly\n- Use eye drops\n- Apply cool compress\n\n**See doctor urgently if:**\n- After eye injury\n- Vision changes\n- Severe pain\n- Red/swollen eye',
      'blurred vision':
          'Blurred vision has many causes.\n\n**Common causes:** Tiredness, dry eyes, glasses needed, diabetes, high blood pressure\n\n**What to do:**\n- Rest eyes\n- Take screen breaks\n- Use eye drops\n\n**See doctor if:**\n- Sudden vision loss\n- Only one eye\n- With pain/headache',
      'sore throat':
          'Usually from viral infection, improves in days.\n\n**What to do:**\n- Gargle salt water\n- Drink warm liquids\n- Use throat lozenges\n- Rest voice\n- Take pain relief\n\n**See doctor if:**\n- Severe pain swallowing\n- White/yellow spots\n- Lasts 1+ week\n- High fever',
      'runny nose':
          'Usually from cold or allergies.\n\n**What to do:**\n- Use saline drops\n- Drink warm fluids\n- Breathe steam\n- Elevate head\n\n**See doctor if:**\n- Lasts 2+ weeks\n- Green/bloody mucus\n- High fever\n- Sinus pain',
      'cough':
          'Cough clears throat, usually improves in weeks.\n\n**What to do:**\n- Drink warm liquids\n- Use cough drops/honey\n- Avoid smoke\n- Rest\n\n**See doctor if:**\n- Lasts 3+ weeks\n- Cough up blood\n- Trouble breathing',
      'ear pain':
          'Ear pain means infection/buildup.\n\n**What to do:**\n- Don\'t insert anything\n- Apply warm compress\n- Take pain relief\n- Avoid water\n\n**See doctor if:**\n- Severe pain\n- Discharge/bleeding\n- Hearing loss\n- Lasts 24+ hours\n- High fever',
      'tooth':
          'Broken/damaged tooth needs prompt care.\n\n**Immediate care:**\n- Rinse with salt water\n- Take pain relief\n- Apply cold compress\n- Avoid hot/cold foods\n- Keep broken piece in milk\n\n**See dentist urgently if:**\n- Broken tooth\n- Sharp edges\n- Severe pain\n- Face/jaw swelling\n- Fever',
      'dental':
          'Broken/damaged tooth needs prompt care.\n\n**Immediate care:**\n- Rinse with salt water\n- Take pain relief\n- Apply cold compress\n- Avoid hot/cold foods\n\n**See dentist urgently if:**\n- Severe pain\n- Face/jaw swelling\n- Fever',
      'toothache':
          'Usually from decay or infection.\n\n**What to do:**\n- Rinse with salt water\n- Floss\n- Take pain relief\n- Apply cold compress\n\n**See dentist if:**\n- Severe pain\n- Face/jaw swelling\n- Fever\n- Lasts 2+ days',
      'gum bleeding':
          'Usually poor hygiene or gum disease.\n\n**What to do:**\n- Brush gently twice daily\n- Floss daily\n- Rinse with salt water\n\n**See dentist if:**\n- Bleeding continues\n- Swollen/red gums\n- Bad breath\n- Gum pain',
      'chest pain':
          '🚨 **This could be serious!** If severe, call 911.\n\n**If mild:**\n- Sit and rest\n- Take deep breaths\n- Stay calm\n\n**Seek help if:**\n- Pressure/tightness\n- Radiates to arm/jaw/back\n- With breathing difficulty\n- With dizziness\n- Lasts 15+ minutes',
      'cough up blood':
          '🚨 **See doctor immediately.**\n\nCoughing up blood needs urgent attention.\n\n**Possible causes:** Lung infection, bronchitis, pneumonia\n\n**Do not wait - seek emergency care.**',
      'shortness of breath':
          '🚨 **If severe, call 911.**\n\n**What to do:**\n- Sit upright\n- Take slow, deep breaths\n- Stay calm\n- Get fresh air\n\n**Seek help if:**\n- Severe breathing difficulty\n- At rest\n- With chest pain/dizziness\n- Lips/nails turn blue',
      'heart palpitations':
          'Palpitations are racing/skipping heart.\n\n**What to do:**\n- Stay calm\n- Sit and rest\n- Deep breaths\n- Avoid caffeine\n\n**See doctor if:**\n- Happens often\n- With chest pain/dizziness\n- After exertion\n- Lasts minutes',
      'stomach pain':
          'Belly pain has many causes.\n\n**If mild:**\n- Rest\n- Sip water\n- Eat bland foods\n- Avoid dairy/fat\n\n**See doctor if:**\n- Very severe\n- High fever (38.5°C+)\n- Vomiting/blood in stool\n- Lasts 24+ hours',
      'nausea':
          'Feeling sick usually passes.\n\n**What to do:**\n- Sit and relax\n- Sip water/ginger ale\n- Light foods (crackers, toast)\n- Avoid strong smells\n\n**See doctor if:**\n- Can\'t keep fluids down\n- Lasts hours\n- Severe belly pain',
      'vomiting':
          'Uncomfortable but temporary.\n\n**What to do:**\n- Rest after\n- Sip water (wait 30 min)\n- Light foods when ready\n- Avoid dairy/fat\n\n**See doctor if:**\n- Lasts 24+ hours\n- Can\'t keep fluids down\n- Severe belly pain\n- Dehydration signs',
      'diarrhea':
          'Usually clears in days.\n\n**What to do:**\n- Drink plenty fluids\n- Eat bland foods\n- Avoid dairy/fat\n- Rest\n\n**See doctor if:**\n- Lasts 3+ days\n- Severe cramps\n- Blood/mucus in stool\n- High fever',
      'constipation':
          'Usually not serious.\n\n**What to do:**\n- Drink more water\n- Eat fiber (fruits, veggies)\n- Exercise\n- Use bathroom when needed\n\n**See doctor if:**\n- No bowel movement 3+ days\n- Severe pain\n- Bleeding\n- Black/tarry stools',
      'heartburn':
          'Burning from acid reflux.\n\n**What to do:**\n- Sit upright\n- Avoid lying down after eating\n- Limit spicy/fatty foods\n- Try antacids\n\n**See doctor if:**\n- Frequent (2+ weekly)\n- Severe pain\n- Difficulty swallowing',
      'urinary pain':
          'Usually infection.\n\n**What to do:**\n- Drink plenty water\n- Avoid irritants\n- Take pain relief\n- Warm compress\n\n**See doctor if:**\n- Burning/pain urinating\n- Cloudy/bloody urine\n- Fever\n- Back/side pain',
      'urine pain':
          'Usually infection.\n\n**What to do:**\n- Drink plenty water\n- Avoid irritants\n- Take pain relief\n\n**See doctor if:**\n- Burning/pain urinating\n- Cloudy/bloody urine\n- Fever',
      'rash':
          'Rash is skin change from allergies/infection/irritation.\n\n**What to do:**\n- Identify trigger\n- Keep clean/dry\n- Moisturize\n- Don\'t scratch\n- Anti-itch cream\n\n**See doctor if:**\n- Spreads rapidly\n- Blisters\n- With fever\n- Warm/draining',
      'itching':
          'Itching from dry skin/allergies/infection.\n\n**What to do:**\n- Moisturize\n- Short warm showers\n- Avoid harsh soaps\n- Don\'t scratch\n- Anti-itch cream\n\n**See doctor if:**\n- Severe/persistent\n- With rash\n- Prevents sleep',
      'wound':
          'Proper care prevents infection.\n\n**What to do:**\n- Wash hands\n- Clean with soap/water\n- Antibiotic ointment\n- Clean bandage\n- Change daily\n\n**See doctor if:**\n- Deep/large\n- Can\'t stop bleeding\n- Signs infection\n- From dirty object',
      'burn':
          'Treatment depends on severity.\n\n**Minor burns:**\n- Cool immediately\n- Remove tight items\n- Antibiotic ointment\n- Sterile bandage\n- Pain relief\n\n**Emergency if:**\n- Severe/large\n- Blistering\n- White/charred skin',
      'ankle sprain':
          'Stretched/torn ligament.\n\n**RICE method:**\n- Rest\n- Ice 15-20 min, every 2-3 hours\n- Compression wrap\n- Elevation\n- Pain relief\n\n**See doctor if:**\n- Can\'t bear weight\n- Severe swelling\n- Numbness/tingling',
      'sprain':
          'Stretched/torn ligament.\n\n**RICE method:**\n- Rest\n- Ice 15-20 min\n- Compression\n- Elevation\n- Pain relief\n\n**See doctor if:**\n- Severe pain/swelling\n- Can\'t use limb\n- Numbness',
      'muscle pain':
          'From overuse/strain.\n\n**What to do:**\n- Rest\n- Heat pad\n- Gentle stretching\n- Pain relief\n- Massage\n\n**Prevent:**\n- Warm up\n- Stretch after\n- Don\'t overdo\n\n**See doctor if:**\n- Severe\n- No improvement 1+ week',
      'joint pain':
          'From arthritis/injury/overuse.\n\n**What to do:**\n- Rest\n- Ice or heat\n- Pain relief\n- Gentle movement\n\n**See doctor if:**\n- Lasts 2+ weeks\n- Swelling/redness\n- Can\'t move\n- After injury',
      'leg pain':
          'Leg pain can come from muscle strain, injury, nerve or blood flow problems.\n\n'
          '**If mild after activity:**\n'
          '- Rest and avoid heavy exercise\n'
          '- Elevate the leg and apply an ice pack 15–20 minutes at a time\n'
          '- Use over-the-counter pain relief if needed\n\n'
          '**See a doctor urgently if:**\n'
          '- Sudden severe leg pain\n'
          '- Swelling, redness, or the leg feels very warm\n'
          '- Pain with chest pain or shortness of breath\n'
          '- You cannot walk or move the leg properly',
      'back pain':
          'Very common, usually improves.\n\n**What to do:**\n- Rest 1-2 days\n- Ice or heat\n- Pain relief\n- Gentle stretching\n- Good posture\n\n**See doctor if:**\n- Severe\n- Radiates to legs\n- Numbness/tingling\n- Loss of bladder control',
      'neck pain':
          'From tension/strain/posture.\n\n**What to do:**\n- Rest\n- Heat\n- Gentle stretching\n- Pain relief\n- Good posture\n\n**See doctor if:**\n- Severe\n- After injury\n- Weakness/numbness in arms',
      'fatigue':
          'Tiredness usually temporary.\n\n**Causes:** Not enough sleep, stress, poor diet, illness\n\n**What to do:**\n- Sleep 7-9 hours\n- Healthy foods\n- Exercise\n- Manage stress\n\n**See doctor if:**\n- Extreme tiredness\n- Lasting weeks',
      'cold':
          'Viral infection, improves in 7-10 days.\n\n**What to do:**\n- Rest\n- Drink water/warm fluids\n- Saline drops\n- Vitamin C\n- Salt water gargle\n\n**See doctor if:**\n- Fever 39°C+\n- Breathing difficulty\n- Colored mucus 2+ weeks',
      'flu':
          'More serious than cold, 3-7 days bad.\n\n**What to do:**\n- Rest in bed\n- Drink fluids\n- Pain/fever medicine\n- Stay home\n\n**See doctor if:**\n- Breathing difficulty\n- Chest pain\n- Confusion\n- No improvement 7+ days',
      'allergies':
          'Body reacts to harmless substances.\n\n**Symptoms:** Sneezing, itching, watery eyes, runny nose, rash\n\n**What to do:**\n- Avoid triggers\n- Take antihistamine\n- Saline rinse\n- Keep clean\n\n**See doctor if:**\n- Severe reactions\n- Breathing difficulty',
      'inflammation':
          'Body\'s response to injury/infection.\n\n**What to do:**\n- Rest\n- Ice (first 48 hours)\n- Compression\n- Elevation\n- Anti-inflammatory\n\n**See doctor if:**\n- Severe swelling\n- Spreading redness\n- No improvement',
      'hair loss':
          'From genetics, hormones, stress, nutrition.\n\n**What to do:**\n- Protein-rich foods\n- Biotin/iron supplements\n- Manage stress\n- Gentle hair care\n\n**See doctor if:**\n- Sudden loss\n- Large patches\n- After medications',
      'hair growth':
          'Improve with nutrition and care.\n\n**Eat:**\n- Protein (chicken, fish, eggs, beans)\n- Biotin (eggs, nuts, seeds)\n- Iron (red meat, spinach)\n- Vitamin C (citrus)\n\n**Hair care:**\n- Wash 2-3 weekly\n- Gentle shampoo\n- Avoid tight styles\n- Limit heat\n\n**Lifestyle:**\n- Sleep 7-9 hours\n- Exercise\n- Manage stress\n- Stay hydrated',
    };

    for (final entry in symptoms.entries) {
      if (text.contains(entry.key)) {
        return entry.value;
      }
    }

    // Medications
    final medications = {
      'paracetamol':
          'Paracetamol reduces fever and pain.\n\n**Dose:** 500-1000 mg every 4-6 hours (max 3000-4000 mg/day)\n**For children:** Follow weight-based dosing\n**Caution:** Don\'t exceed daily limit',
      'ibuprofen':
          'Ibuprofen reduces fever, pain, swelling.\n\n**Dose:** 200-400 mg every 4-6 hours\n**Take with food** to avoid stomach upset\n**Caution:** Not for stomach ulcers',
      'antibiotic':
          'Antibiotics fight bacteria, NOT viruses.\n\n**Always:**\n- Take as prescribed\n- Complete full course\n- Don\'t share\n- Tell doctor allergies',
      'aspirin':
          'Aspirin reduces pain/fever, prevents clots.\n\n**Do NOT give to children**\n**Take with food**\n**Talk to doctor** if on blood thinners',
    };

    for (final entry in medications.entries) {
      if (text.contains(entry.key)) return entry.value;
    }

    // Wellness
    if (text.contains('sleep') || text.contains('insomnia')) {
      return 'Good sleep is important!\n\n**Sleep tips:**\n- Same bedtime each night\n- Cool, dark bedroom\n- No screens 1 hour before\n- No caffeine after 2 PM\n- Exercise daily\n- No large meals late\n\n**If persistent:** Talk to doctor';
    }

    if (text.contains('stress') || text.contains('anxiety')) {
      return 'Stress is normal.\n\n**Quick relief:**\n- Deep breaths (4-4-4)\n- Walk\n- Calm music\n- Time with loved ones\n\n**Daily habits:**\n- Exercise\n- Healthy eating\n- Good sleep\n- Limit caffeine\n\n**When to get help:** If interferes with daily life';
    }

    if (text.contains('exercise') || text.contains('workout')) {
      return 'Exercise is great!\n\n**Recommended:** 150 min moderate activity weekly (30 min, 5 days)\n\n**Examples:** Brisk walking, dancing, swimming, cycling\n\n**Safety tips:**\n- Start slowly\n- Warm up 5 min\n- Cool down\n- Stay hydrated\n- Stop if pain';
    }

    if (text.contains('diet') || text.contains('nutrition')) {
      return 'Good nutrition keeps you healthy!\n\n**Eat more:**\n- Fruits and vegetables\n- Whole grains\n- Lean proteins\n- Low-fat dairy\n\n**Limit:**\n- Sugar and sweets\n- Processed foods\n- Salt\n- Alcohol\n\n**Drink:** 6-8 glasses water daily';
    }

    if (text.contains('vaccine') || text.contains('vaccination')) {
      return 'Vaccines protect from serious diseases.\n\n**Common:** Flu, COVID-19, tetanus, measles\n\n**Safe?** Yes! Side effects usually mild (sore arm, low fever)\n\n**Talk to doctor about:**\n- Which vaccines needed\n- Health conditions\n- Best timing\n\n**Vaccines save lives!**';
    }

    if (text.contains('advice') || text.contains('tips')) {
      return '**Health Advice for Better Living:**\n\n**Daily Habits:**\n- 8-10 glasses water\n- 7-9 hours sleep\n- 20-30 min walk\n- 5 fruits/veggies\n- Limit screen time\n\n**Mental Health:**\n- Meditation\n- Time with family\n- Enjoy activities\n- Manage stress\n\n**Preventive Care:**\n- Regular checkups\n- Monitor BP/weight\n- Keep vaccinations\n- Good hygiene';
    }

    if (text.contains('weight') || text.contains('lose weight')) {
      return '**Weight Management:**\n\n**Safe loss:** 0.5-1 kg/week\n\n**What to do:**\n- Whole foods\n- Protein at meals\n- Vegetables\n- Water instead soda\n- Exercise 30+ min\n- Food diary\n- Good sleep\n\n**Avoid:**\n- Crash diets\n- Skipping meals\n- Late eating\n- Processed foods';
    }

    if (text.contains('blood pressure') || text.contains('hypertension')) {
      return '**Blood Pressure Management:**\n\n**Normal:** <120/80\n**Elevated:** 120-129 and <80\n**High:** ≥130/80\n\n**How to lower:**\n- Reduce salt\n- Exercise 30 min daily\n- Lose weight\n- Limit alcohol\n- Manage stress\n- Potassium foods\n- Good sleep\n\n**Monitor regularly**';
    }

    if (text.contains('diabetes') || text.contains('blood sugar')) {
      return '**Blood Sugar & Diabetes:**\n\n**Prevention:**\n- Healthy weight\n- Regular exercise\n- Whole grains\n- Limit sugar\n- Drink water\n- Get screened\n\n**Foods to eat:**\n- Whole grains\n- Lean proteins\n- Non-starchy veggies\n- Low-fat dairy\n\n**Watch for:** Excessive thirst, frequent urination, fatigue, blurred vision';
    }

    if (text.contains('cholesterol') || text.contains('heart health')) {
      return '**Heart Health:**\n\n**Keep heart healthy:**\n- Exercise 30+ min daily\n- Don\'t smoke\n- Healthy weight\n- Manage stress\n- Good sleep\n- Limit alcohol\n\n**Heart-friendly foods:**\n- Fatty fish (salmon)\n- Nuts/seeds\n- Whole grains\n- Fruits/veggies\n- Olive oil';
    }

    if (text.contains('immune') || text.contains('boost immune')) {
      return '**Strengthen Immune System:**\n\n**Foods:**\n- Citrus (vitamin C)\n- Berries\n- Dark leafy greens\n- Garlic\n- Yogurt (probiotics)\n- Almonds (vitamin E)\n\n**Daily habits:**\n- Sleep 7-9 hours\n- Exercise 30+ min\n- Manage stress\n- Stay hydrated\n- Hand washing\n- No smoking';
    }
    // Return marker for unknown queries - let _sendMessage handle with _gptEnabled
    return '__UNKNOWN__';
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  String? _lastTopic;

  @override
  void initState() {
    super.initState();

    _messages.add(ChatMessage(
      text:
          'Hello! I\'m your LifeCare+ AI assistant. How can I help you today?',
      isUser: false,
    ));
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      var responseText = await LocalChatBot.generateResponse(
        text,
        lastTopic: _lastTopic,
      );

      // If the local bot cannot answer, show a safe offline message
      // instead of calling any external AI service.
      if (responseText == '__UNKNOWN__') {
        responseText =
            'I\'m designed to give general health information for common '
            'symptoms only and work fully offline.\n\n'
            'For this specific question, please consult a qualified healthcare '
            'professional for accurate diagnosis and treatment.';
      }

      // Track current topic
      final lowerText = text.toLowerCase();
      final symptomTopics = [
        'fever',
        'headache',
        'migraine',
        'dizziness',
        'vertigo',
        'eye pain',
        'blurred vision',
        'sore throat',
        'runny nose',
        'cough',
        'ear pain',
        'tooth',
        'dental',
        'toothache',
        'gum bleeding',
        'chest pain',
        'shortness of breath',
        'stomach pain',
        'nausea',
        'vomiting',
        'diarrhea',
        'constipation',
        'heartburn',
        'urinary pain',
        'rash',
        'itching',
        'wound',
        'burn',
        'sprain',
        'muscle pain',
        'joint pain',
        'back pain',
        'neck pain',
        'fatigue',
        'cold',
        'flu',
        'allergies',
        'inflammation',
        'hair loss',
        'hair growth'
      ];

      bool foundNewTopic = false;

for (final topic in symptomTopics) {
  if (lowerText.contains(topic)) {
    _lastTopic = topic;
    foundNewTopic = true;
    break;
  }
}

if (!foundNewTopic) {
  // Do NOT reuse old topic for new questions
  if (!['ok', 'okay', 'then', 'what next', 'next'].contains(lowerText)) {
    _lastTopic = null;
  }
}


      setState(() {
        _messages.add(ChatMessage(text: responseText, isUser: false));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'I apologize, something went wrong. Please try again.',
          isUser: false,
        ));
        _isLoading = false;
      });
      print('Error: $e');
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        title: const Text('AI Health Assistant'),
        backgroundColor: const Color(0xFF1A2332),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'New Chat',
            onPressed: () {
              setState(() {
                _messages.clear();
                _messages.add(ChatMessage(
                  text:
                      'Hello! I\'m your LifeCare+ AI assistant. How can I help you today?',
                  isUser: false,
                ));
                _lastTopic = null;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF2A2F3E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: message.isUser
                        ? Text(
                            message.text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          )
                        : MarkdownBody(
                            data: message.text,
                            styleSheet: MarkdownStyleSheet(
                              p: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                              strong: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                              ),
                              em: const TextStyle(
                                color: Colors.white60,
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFF1A2332),
              border: Border(
                top: BorderSide(color: Color(0xFF2A2F3E)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Ask about health symptoms...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: Color(0xFF4CAF50)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF4CAF50),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
