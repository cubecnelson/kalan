import 'package:web/web.dart' as web;

void speak(String text) {
  final utter = web.SpeechSynthesisUtterance(text);
  utter.lang = 'zh-HK';
  utter.rate = 0.94;
  web.window.speechSynthesis.cancel();
  web.window.speechSynthesis.speak(utter);
}
