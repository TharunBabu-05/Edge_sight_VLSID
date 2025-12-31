import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static GenerativeModel? _model;
  
  static GenerativeModel get model {
    _model ??= GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
    );
    return _model!;
  }
  
  /// Send a text message to Gemini and get a response
  static Future<String> chat(String message) async {
    try {
      final content = [Content.text(message)];
      final response = await model.generateContent(content);
      return response.text ?? 'No response from Gemini';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
  
  /// Generate medical tips based on health concern
  static Future<String> generateMedicalTips(String healthNote) async {
    final prompt = '''The user described their health concern as: "$healthNote"

Please provide:
1. General wellness tips and suggestions (2-3 tips)
2. Common over-the-counter information (if applicable)
3. Always include: "This is not a medical diagnosis. Please consult a qualified doctor."

Keep it brief and friendly.''';
    
    return await chat(prompt);
  }
  
  /// Generate mental health tips based on emotion
  static Future<String> generateMentalHealthTips(String emotion, String emotionType) async {
    final emotionContext = emotionType == 'face' 
        ? 'facial expression indicating: $emotion'
        : 'emotional state: $emotion';
    
    final prompt = '''The user is showing a $emotionContext.

Provide 3 brief, practical mental health tips to support their well-being:
1. Immediate coping strategy
2. Mindfulness or breathing technique
3. Activity or lifestyle suggestion

Keep each tip to 1-2 sentences. Be supportive and positive.''';
    
    return await chat(prompt);
  }
  
  /// Detect emotion from text
  static Map<String, dynamic> detectVoiceEmotion(String text) {
    final textLower = text.toLowerCase();
    final words = textLower.split(' ');
    
    // Emotion keyword dictionaries with weights
    final Map<String, Map<String, double>> emotionKeywords = {
      'happy': {
        'happy': 2, 'glad': 2, 'joyful': 2, 'wonderful': 2, 'great': 1.5,
        'amazing': 1.5, 'awesome': 1.5, 'fantastic': 1.5, 'excellent': 1.5,
        'love': 1, 'smile': 2, 'laughing': 2, 'fun': 1, 'delighted': 2,
        'pleased': 1.5, 'good': 1, 'brilliant': 1.5, 'excited': 1.5,
        'grateful': 2, 'content': 1.5, 'proud': 1.5, 'success': 1.5,
      },
      'sad': {
        'sad': 2, 'unhappy': 2, 'down': 1.5, 'depressed': 2, 'miserable': 2,
        'upset': 2, 'crying': 2, 'tears': 2, 'broken': 2, 'lonely': 2,
        'alone': 1.5, 'pain': 2, 'hurt': 1.5, 'bad': 1, 'terrible': 1.5,
        'awful': 1.5, 'worst': 1.5, 'sorry': 1, 'regret': 2, 'failed': 2,
        'disappointed': 2, 'heartbroken': 2, 'suffer': 2, 'hopeless': 2,
      },
      'excited': {
        'excited': 2, 'thrilled': 2, 'pumped': 2, 'energized': 2,
        'enthusiastic': 2, 'eager': 1.5, 'incredible': 1.5, 'stoked': 2,
        'hyped': 2, 'buzzing': 2, 'ecstatic': 2, 'winning': 2, 'won': 1.5,
      },
      'anxious': {
        'anxious': 2, 'worried': 2, 'stressed': 2, 'nervous': 2, 'panic': 2,
        'scared': 2, 'fear': 2, 'afraid': 2, 'terrified': 2, 'restless': 1.5,
        'tense': 1.5, 'uneasy': 1.5, 'concerned': 1, 'troubled': 1.5,
        'overwhelmed': 2, 'pressure': 1.5, 'deadline': 1.5, 'shaking': 1.5,
      },
      'calm': {
        'calm': 2, 'peaceful': 2, 'relaxed': 2, 'serene': 2, 'tranquil': 2,
        'peace': 2, 'content': 1.5, 'satisfied': 1.5, 'composed': 2,
        'balanced': 1.5, 'steady': 1.5, 'cool': 1, 'chill': 1.5, 'relaxing': 2,
        'meditate': 2, 'zen': 2, 'mindful': 2, 'quiet': 1, 'okay': 1, 'fine': 1,
      },
      'angry': {
        'angry': 2, 'furious': 2, 'rage': 2, 'mad': 2, 'irritated': 2,
        'annoyed': 1.5, 'frustrated': 1.5, 'livid': 2, 'enraged': 2,
        'hostile': 2, 'bitter': 1.5, 'hate': 2, 'hateful': 2, 'disgusted': 1.5,
        'rude': 1.5, 'disrespect': 1.5, 'insult': 1.5, 'offensive': 1.5,
      },
      'surprised': {
        'surprised': 2, 'shocked': 2, 'astonished': 2, 'amazed': 2,
        'stunned': 2, 'wow': 1.5, 'unexpected': 2, 'shocking': 1.5,
        'unbelievable': 1.5, 'incredible': 1.5, 'unreal': 1.5, 'whoa': 1.5,
      },
    };
    
    // Calculate scores for each emotion
    final Map<String, double> scores = {};
    for (final entry in emotionKeywords.entries) {
      double score = 0;
      for (final word in words) {
        score += entry.value[word] ?? 0;
      }
      scores[entry.key] = score;
    }
    
    // Find emotion with highest score
    String detectedEmotion = 'neutral';
    double maxScore = 0;
    for (final entry in scores.entries) {
      if (entry.value > maxScore) {
        maxScore = entry.value;
        detectedEmotion = entry.key;
      }
    }
    
    // If no keywords found, return neutral
    if (maxScore == 0) {
      return {
        'emotion': 'neutral',
        'confidence': 0.5,
        'explanation': 'No specific emotion detected',
      };
    }
    
    // Normalize confidence
    final double confidence = (maxScore / 50).clamp(0.5, 1.0);
    
    return {
      'emotion': detectedEmotion,
      'confidence': confidence,
      'explanation': 'Detected $detectedEmotion',
    };
  }
}
