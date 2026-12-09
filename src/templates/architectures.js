export function buildArchitectureTemplates(opts) {
  const { projectName, architecture, stateManager } = opts;
  const files = {};

  const homeWidgetCode = buildHomeAndStateFiles(files, {
    projectName,
    architecture,
    stateManager,
  });

  files['lib/main.dart'] = `import 'package:flutter/material.dart';
${stateManager === 'riverpod' ? "import 'package:flutter_riverpod/flutter_riverpod.dart';\n" : ''}${
    stateManager === 'provider' ? "import 'package:provider/provider.dart';\n" : ''
  }import 'app.dart';
import 'core/config/env_config.dart';
${
  stateManager === 'provider'
    ? `import '${homeWidgetCode.providerImport}';\n`
    : ''
}
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  EnvConfig.validate();
  runApp(
${
  stateManager === 'riverpod'
    ? '    const ProviderScope(child: App()),'
    : stateManager === 'provider'
    ? `    ChangeNotifierProvider(\n      create: (_) => ${homeWidgetCode.providerClass}(),\n      child: const App(),\n    ),`
    : '    const App(),'
}
  );
}
`;

  files['lib/app.dart'] = `import 'package:flutter/material.dart';
import '${homeWidgetCode.screenImport}';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${projectName}',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ${homeWidgetCode.screenClass}(),
    );
  }
}
`;

  return files;
}

function buildHomeAndStateFiles(files, { architecture, stateManager }) {
  if (architecture === 'clean') {
    // Clean Architecture: domain / data / presentation
    files['lib/features/health/domain/entities/security_status.dart'] = `class SecurityStatus {
  const SecurityStatus({
    required this.isHttpsEnforced,
    required this.isStorageEncrypted,
  });

  final bool isHttpsEnforced;
  final bool isStorageEncrypted;
}
`;
    files['lib/features/health/domain/repositories/security_repository.dart'] = `import '../entities/security_status.dart';

abstract class SecurityRepository {
  Future<SecurityStatus> checkStatus();
}
`;
    files['lib/features/health/data/repositories/security_repository_impl.dart'] = `import '../../domain/entities/security_status.dart';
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
`;
    files['lib/features/health/domain/usecases/get_security_status.dart'] = `import '../entities/security_status.dart';
import '../repositories/security_repository.dart';

class GetSecurityStatus {
  const GetSecurityStatus(this._repository);

  final SecurityRepository _repository;

  Future<SecurityStatus> call() => _repository.checkStatus();
}
`;

    if (stateManager === 'bloc') {
      files['lib/features/health/presentation/bloc/health_cubit.dart'] = `import 'package:flutter_bloc/flutter_bloc.dart';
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
`;
      files['lib/features/health/presentation/pages/home_page.dart'] = `import 'package:flutter/material.dart';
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
      create: (_) => HealthCubit(GetSecurityStatus(SecurityRepositoryImpl()))..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('ScaffoldCore (Clean + BLoC)')),
        body: BlocBuilder<HealthCubit, SecurityStatus?>(
          builder: (context, status) {
            if (status == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Text(
                'HTTPS: \${status.isHttpsEnforced} | Encrypted Storage: \${status.isStorageEncrypted}',
              ),
            );
          },
        ),
      ),
    );
  }
}
`;
      return {
        screenImport: 'features/health/presentation/pages/home_page.dart',
        screenClass: 'HomePage',
      };
    }

    // Clean + Riverpod or Provider fallback
    files['lib/features/health/presentation/pages/home_page.dart'] = `import 'package:flutter/material.dart';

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
`;
    if (stateManager === 'provider') {
      files['lib/features/health/presentation/providers/health_provider.dart'] = `import 'package:flutter/foundation.dart';

class HealthProvider extends ChangeNotifier {
  bool _ready = true;
  bool get ready => _ready;

  void refresh() {
    _ready = true;
    notifyListeners();
  }
}
`;
      return {
        screenImport: 'features/health/presentation/pages/home_page.dart',
        screenClass: 'HomePage',
        providerImport: 'features/health/presentation/providers/health_provider.dart',
        providerClass: 'HealthProvider',
      };
    }
    return {
      screenImport: 'features/health/presentation/pages/home_page.dart',
      screenClass: 'HomePage',
    };
  }

  if (architecture === 'feature_first') {
    files['lib/features/home/data/home_repository.dart'] = `import '../../../core/config/env_config.dart';

class HomeRepository {
  String getEndpointSummary() => EnvConfig.apiBaseUrl;
}
`;
    if (stateManager === 'riverpod') {
      files['lib/features/home/presentation/home_controller.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(),
);

final endpointSummaryProvider = Provider<String>(
  (ref) => ref.watch(homeRepositoryProvider).getEndpointSummary(),
);
`;
      files['lib/features/home/presentation/home_screen.dart'] = `import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final endpoint = ref.watch(endpointSummaryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (Feature-First + Riverpod)')),
      body: Center(child: Text('Secure Endpoint: \$endpoint')),
    );
  }
}
`;
      return {
        screenImport: 'features/home/presentation/home_screen.dart',
        screenClass: 'HomeScreen',
      };
    }

    // Feature-first with Provider or BLoC
    files['lib/features/home/presentation/home_screen.dart'] = `import 'package:flutter/material.dart';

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
`;
    if (stateManager === 'provider') {
      files['lib/features/home/presentation/home_provider.dart'] = `import 'package:flutter/foundation.dart';

class HomeProvider extends ChangeNotifier {
  int _counter = 0;
  int get counter => _counter;

  void increment() {
    _counter++;
    notifyListeners();
  }
}
`;
      return {
        screenImport: 'features/home/presentation/home_screen.dart',
        screenClass: 'HomeScreen',
        providerImport: 'features/home/presentation/home_provider.dart',
        providerClass: 'HomeProvider',
      };
    }
    return {
      screenImport: 'features/home/presentation/home_screen.dart',
      screenClass: 'HomeScreen',
    };
  }

  // Default: MVVM (small scale)
  files['lib/models/app_status_model.dart'] = `class AppStatusModel {
  const AppStatusModel({required this.environment});

  final String environment;
}
`;
  files['lib/viewmodels/home_viewmodel.dart'] = `import 'package:flutter/foundation.dart';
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
`;
  files['lib/views/home_view.dart'] = `import 'package:flutter/material.dart';
${stateManager === 'provider' ? "import 'package:provider/provider.dart';\nimport '../viewmodels/home_viewmodel.dart';\n" : ''}
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
${
  stateManager === 'provider'
    ? '    final vm = context.watch<HomeViewModel>();\n'
    : ''
}    return Scaffold(
      appBar: AppBar(title: const Text('ScaffoldCore (MVVM)')),
      body: Center(
        child: Text(${
          stateManager === 'provider'
            ? "'Environment: \${vm.status.environment}'"
            : "'MVVM Secure Base Ready'"
        }),
      ),
    );
  }
}
`;
  return {
    screenImport: 'views/home_view.dart',
    screenClass: 'HomeView',
    providerImport: 'viewmodels/home_viewmodel.dart',
    providerClass: 'HomeViewModel',
  };
}
