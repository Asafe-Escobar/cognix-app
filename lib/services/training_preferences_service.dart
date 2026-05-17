import 'package:shared_preferences/shared_preferences.dart';

class TrainingPreferencesService {
  static const _questionCountKey = 'training_question_count';
  static const _showTipsKey = 'training_show_tips';
  static const _historyKey = 'training_viewed_disciplines';

  static Future<void> saveQuestionCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_questionCountKey, count);
  }

  static Future<int> getQuestionCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_questionCountKey) ?? 10;
  }

  static Future<void> saveShowTips(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showTipsKey, show);
  }

  static Future<bool> getShowTips() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showTipsKey) ?? true;
  }

  static Future<void> addViewedDiscipline(String discipline) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_historyKey) ?? [];
    list.remove(discipline);
    list.insert(0, discipline);
    if (list.length > 10) list.removeLast();
    await prefs.setStringList(_historyKey, list);
  }

  static Future<List<String>> getViewedDisciplines() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }
}
