class ModuleManager {
  static final ModuleManager instance = ModuleManager._init();
  String currentModule = 'chat';

  ModuleManager._init();

  // Parse voice command and determine which module to switch to
  String? parseCommand(String text) {
    final lowerText = text.toLowerCase();

    // Module switching commands
    if (lowerText.contains('open diary') || lowerText.contains('diary mode')) {
      return 'diary';
    } else if (lowerText.contains('mental assist') || 
               lowerText.contains('emotional') || 
               lowerText.contains('feeling')) {
      return 'emotional';
    } else if (lowerText.contains('parental') || 
               lowerText.contains('parent mode')) {
      return 'parental';
    } else if (lowerText.contains('medical') || 
               lowerText.contains('medicine') || 
               lowerText.contains('health')) {
      return 'medical';
    } else if (lowerText.contains('settings') || 
               lowerText.contains('preferences')) {
      return 'settings';
    } else if (lowerText.contains('go back') || 
               lowerText.contains('main menu') || 
               lowerText.contains('home')) {
      return 'chat';
    } else if (lowerText.contains('ocr') || 
               lowerText.contains('text scan') || 
               lowerText.contains('read text')) {
      return 'ocr';
    } else if (lowerText.contains('detect') || 
               lowerText.contains('object detection') || 
               lowerText.contains('find objects')) {
      return 'detect';
    }

    return null; // No module switch detected
  }

  void setModule(String module) {
    currentModule = module;
  }

  String getModule() {
    return currentModule;
  }

  String getModuleDisplayName() {
    switch (currentModule) {
      case 'chat':
        return 'AI Chat';
      case 'diary':
        return 'Daily Diary';
      case 'emotional':
        return 'Emotional Support';
      case 'parental':
        return 'Parental Control';
      case 'medical':
        return 'Medical Assistant';
      case 'settings':
        return 'Settings';
      case 'ocr':
        return 'OCR Scanner';
      case 'detect':
        return 'Object Detection';
      default:
        return 'Unknown';
    }
  }
}
