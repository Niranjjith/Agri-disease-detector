class AiChatbotService {
  // Simple rule-based AI chatbot for agricultural triage
  // In production, this would use a proper NLP model or API

  Future<String> getResponse(String userMessage) async {
    final lowerMessage = userMessage.toLowerCase();

    // Disease-related queries
    if (lowerMessage.contains('disease') || lowerMessage.contains('sick')) {
      return 'I can help you identify plant diseases. Please describe the symptoms you\'re seeing, or use the camera feature to take a photo for real-time detection.';
    }

    // Weather-related queries
    if (lowerMessage.contains('weather') || lowerMessage.contains('rain') || lowerMessage.contains('temperature')) {
      return 'Check the Weather tab for current conditions and disease risk forecasts. High humidity and moderate temperatures can increase disease risk.';
    }

    // Soil-related queries
    if (lowerMessage.contains('soil') || lowerMessage.contains('fertilizer') || lowerMessage.contains('nutrient')) {
      return 'For soil health, check the Analytics dashboard. Optimal soil moisture is 40-60%, and pH should be between 6.0-7.0 for most crops.';
    }

    // Irrigation queries
    if (lowerMessage.contains('water') || lowerMessage.contains('irrigation')) {
      return 'The Analytics dashboard shows irrigation predictions based on soil moisture sensors. Water when soil moisture drops below 40%.';
    }

    // Pest queries
    if (lowerMessage.contains('pest') || lowerMessage.contains('insect')) {
      return 'For pest management, I recommend checking your crops regularly. If you see pests, consider organic pesticides or consult with an agronomist.';
    }

    // General help
    if (lowerMessage.contains('help') || lowerMessage.contains('how')) {
      return 'I can help with:\n• Disease identification\n• Weather-based risk assessment\n• Soil and irrigation advice\n• General farming questions\n\nWould you like to know more about any specific topic?';
    }

    // Default response
    return 'I understand you\'re asking about "$userMessage". For detailed assistance, I recommend:\n1. Using the camera for disease detection\n2. Checking the Weather tab for risk forecasts\n3. Viewing Analytics for sensor data\n\nWould you like me to connect you with a human expert?';
  }
}

