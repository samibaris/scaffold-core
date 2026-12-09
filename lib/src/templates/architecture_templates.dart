import '../config.dart';

class _HomeWiring {
  const _HomeWiring({
    required this.screenImport,
    required this.screenClass,
    this.providerImport,
    this.providerClass,
  });

  final String screenImport;
  final String screenClass;
  final String? providerImport;
  final String? providerClass;
}

Map<String, String> buildArchitectureTemplates(ScaffoldOptions opts) {
  final files = <String, String>{};
  final wiring = _buildHomeAndStateFiles(files, opts);

  final stateImport = opts.stateManager == 'riverpod'
      ? "import 'package:flutter_riverpod/flutter_riverpod.dart';\n"
      : opts.stateManager == 'provider'
          ? "import 'package:provider/provider.dart';\n"
          : '';

  final providerImportLine =
      opts.stateManager == 'provider' && wiring.providerImport != null
          ? "import '${wiring.providerImport}';\n"
          : '';

  final rootWidget = opts.stateManager == 'riverpod'
      ? '    const ProviderScope(child: App()),'
      : opts.stateManager == 'provider' && wiring.providerClass != null
          ? '    ChangeNotifierProvider(\n      create: (_) => ${wiring.providerClass}(),\n      child: const App(),\n    ),'
          : '    const App(),';

  files['lib/main.dart'] = '''import 'package:flutter/material.dart';
${stateImport}import 'app.dart';
import 'core/config/env_config.dart';
$providerImportLine
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  EnvConfig.validate();
  runApp(
$rootWidget
  );
}
''';

  files['lib/app.dart'] = '''import 'package:flutter/material.dart';
import '${wiring.screenImport}';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${opts.projectName}',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ${wiring.screenClass}(),
    );
  }
}
''';

  return files;
}

_HomeWiring _buildHomeAndStateFiles(
  Map<String, String> files,
  ScaffoldOptions opts,
) {
  if (opts.architecture == 'clean') {
    files['lib/features/health/domain/entities/security_status.dart'] = r'''class SecurityStatus {
  const SecurityStatus({
    required this.isHttpsEnforced,
    required this.isStorageEncrypted,
  });

  final bool isHttpsEnforced;
  final bool isStorageEncrypted;
}
''';
    files['lib/features/health/domain/repositories/security_repository.dart'] = r'''import '../entities/security_status.dart';

abstract class SecurityRepository {
  Future<SecurityStatus> checkStatus();
}
''';
    files['lib/features/health/data/repositories/security_repository_impl.dart'] = r'''import '../../domain/entities/security_status.dart';
import '../../domain/repositories/security_repository.dart';
import '../../../../core/config/env_config.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  @override
  Future<SecurityStatus> checkStatus() async {
    return SecurityStatus(
      isHttpsEnforced: EnvConfig.apiBaseUrl.startsWith('https://'),
      isStorageEncrypted: true,
    );
  }
}
''';
    files['lib/features/health/domain/usecases/get_security_status.dart'] = r'''import '../entities/security_status.dart';
import '../repositories/security_repository.dart';

class GetSecurityStatus {
  const GetSecurityStatus(this._repository);

  final SecurityRepository _repository;

  Future<SecurityStatus> call() => _repository.checkStatus();
}
''';

    if (opts.stateManager == 'bloc') {
      files['lib/features/health/presentation/bloc/health_cubit.dart'] = r'''import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/security_status.dart';
import '../../domain/usecases/get_security_status.dart';

class HealthCubit extends Cubit<SecurityStatus?> {
  HealthCubit(this._getSecurityStatus) : super(null);

  final GetSecurityStatus _getSecurityStatus;

  Future<void> load() async {
    final status = await _getSecurityStatus();
    emit(status);
  }
}
''';
      files['lib/features/health/presentation/pages/home_page.dart'] = r'''import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/security_repository_impl.dart';
import '../../domain/entities/security_status.dart';
import '../../domain/usecases/get_security_status.dart';
import '../bloc/health_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HealthCubit(GetSecurityStatus(SecurityRepositoryImpl()))..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('ScaffoldCore (Clean + BLoC)')),
        body: BlocBuilder<HealthCubit, SecurityStatus?>(
          builder: (context, status) {
            if (status == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Text(
                'HTTPS: ${status.isHttpsEnforced} | Encrypted Storage: ${status.isStorageEncrypted}',
              ),
            );
          },
        ),
      ),
    );
  }
}
''';
      return const _HomeWiring(
        screenImport: 'features/health/presentation/pages/home_page.dart',
        screenClass: 'HomePage',
      );
    }

    files['lib/features/health/presentation/pages/home_page.dart'] = r'''import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (Clean Architecture)')),
      body: const Center(
        child: Text('Clean Architecture + OWASP MASVS Security Base Ready'),
      ),
    );
  }
}
''';

    if (opts.stateManager == 'provider') {
      files['lib/features/health/presentation/providers/health_provider.dart'] = r'''import 'package:flutter/foundation.dart';

class HealthProvider extends ChangeNotifier {
  bool _ready = true;
  bool get ready => _ready;

  void refresh() {
    _ready = true;
    notifyListeners();
  }
}
''';
      return const _HomeWiring(
        screenImport: 'features/health/presentation/pages/home_page.dart',
        screenClass: 'HomePage',
        providerImport:
            'features/health/presentation/providers/health_provider.dart',
        providerClass: 'HealthProvider',
      );
    }

    return const _HomeWiring(
      screenImport: 'features/health/presentation/pages/home_page.dart',
      screenClass: 'HomePage',
    );
  }

  if (opts.architecture == 'feature_first') {
    files['lib/features/home/data/home_repository.dart'] = r'''import '../../../core/config/env_config.dart';

class HomeRepository {
  String getEndpointSummary() => EnvConfig.apiBaseUrl;
}
''';

    if (opts.stateManager == 'riverpod') {
      files['lib/features/home/presentation/home_controller.dart'] = r'''import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(),
);

final endpointSummaryProvider = Provider<String>(
  (ref) => ref.watch(homeRepositoryProvider).getEndpointSummary(),
);
''';
      files['lib/features/home/presentation/home_screen.dart'] = r'''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final endpoint = ref.watch(endpointSummaryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (Feature-First + Riverpod)')),
      body: Center(child: Text('Secure Endpoint: $endpoint')),
    );
  }
}
''';
      return const _HomeWiring(
        screenImport: 'features/home/presentation/home_screen.dart',
        screenClass: 'HomeScreen',
      );
    }

    files['lib/features/home/presentation/home_screen.dart'] = r'''import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (Feature-First)')),
      body: const Center(child: Text('Feature-First Secure Base Ready')),
    );
  }
}
''';

    if (opts.stateManager == 'provider') {
      files['lib/features/home/presentation/home_provider.dart'] = r'''import 'package:flutter/foundation.dart';

class HomeProvider extends ChangeNotifier {
  int _counter = 0;
  int get counter => _counter;

  void increment() {
    _counter++;
    notifyListeners();
  }
}
''';
      return const _HomeWiring(
        screenImport: 'features/home/presentation/home_screen.dart',
        screenClass: 'HomeScreen',
        providerImport: 'features/home/presentation/home_provider.dart',
        providerClass: 'HomeProvider',
      );
    }

    return const _HomeWiring(
      screenImport: 'features/home/presentation/home_screen.dart',
      screenClass: 'HomeScreen',
    );
  }

  // Default: MVVM (small scale)
  files['lib/models/app_status_model.dart'] = r'''class AppStatusModel {
  const AppStatusModel({required this.environment});

  final String environment;
}
''';
  files['lib/viewmodels/home_viewmodel.dart'] = r'''import 'package:flutter/foundation.dart';
import '../core/config/env_config.dart';
import '../models/app_status_model.dart';

class HomeViewModel extends ChangeNotifier {
  AppStatusModel _status = const AppStatusModel(environment: EnvConfig.appEnv);
  AppStatusModel get status => _status;

  void reload() {
    _status = const AppStatusModel(environment: EnvConfig.appEnv);
    notifyListeners();
  }
}
''';

  final useProvider = opts.stateManager == 'provider';
  files['lib/views/home_view.dart'] = '''import 'package:flutter/material.dart';
${useProvider ? "import 'package:provider/provider.dart';\nimport '../viewmodels/home_viewmodel.dart';\n" : ''}
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
${useProvider ? '    final vm = context.watch<HomeViewModel>();\n' : ''}    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (MVVM)')),
      body: Center(
        child: Text(${useProvider ? "'Environment: \${vm.status.environment}'" : "'MVVM Secure Base Ready'"}),
      ),
    );
  }
}
''';

  return const _HomeWiring(
    screenImport: 'views/home_view.dart',
    screenClass: 'HomeView',
    providerImport: 'viewmodels/home_viewmodel.dart',
    providerClass: 'HomeViewModel',
  );
}
