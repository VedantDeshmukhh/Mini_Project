class SmartwatchService {

  void sendVibration(String message) {

    print('[Smartwatch] Vibrating — Message: $message');

  }

  void sendHeartRateAlert(int bpm) {
    if (bpm < 50 || bpm > 120) {

      print('[Smartwatch] ⚠️ Abnormal BPM detected: $bpm — Alert sent!');
    }
  }
}