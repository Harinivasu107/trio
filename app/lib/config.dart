// Set at build time: flutter build apk --dart-define=API_URL=https://your-server.com
// Default works for the Android emulator talking to your computer.
const String baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');
