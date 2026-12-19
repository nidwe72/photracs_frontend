import 'package:cyrodracs_frontend/cyrodracs_frontend.dart';

/// Shown in the tab and the app bar until the backend answers with the
/// configured name (`cyrodracs.app.name`), and when it cannot be reached.
const fallbackName = 'photracs';

void main() => runCyrodracsApp(fallbackName: fallbackName);
