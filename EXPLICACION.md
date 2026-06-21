# CMMS Activos — Explicación Completa del Proyecto

## Requisitos

- Flutter SDK (Dart ^3.12.0)
- Un proyecto Firebase (o usar el existente `flutter-test-c7861`)
- Navegador web o emulador Android

---

## 1. Punto de entrada: `lib/main.dart`

Todo comienza en `main()`. Esto es lo primero que ejecuta Flutter:

```dart
void main() async {
  // 1. Habilita los plugins nativos (Firebase, etc.)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Intenta conectar con Firebase
  bool isFirebaseInitialized = false;
  String errorMessage = '';

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseInitialized = true;
  } catch (e) {
    errorMessage = e.toString();
  }

  // 3. Arranca la app
  runApp(
    ProviderScope(
      child: isFirebaseInitialized
          ? const CMMSApp()
          : FirebaseErrorApp(error: errorMessage),
    ),
  );
}
```

**¿Qué hace cada línea?**

| Línea | Propósito |
|-------|-----------|
| `WidgetsFlutterBinding.ensureInitialized()` | Necesario cuando usas `async` antes de `runApp`. Sin esto, Firebase y otros plugins nativos no funcionan. |
| `Firebase.initializeApp(options: ...)` | Lee la configuración desde `lib/firebase_options.dart`, que se genera con `flutterfire configure`. Conecta con el proyecto Firebase `flutter-test-c7861`. |
| `ProviderScope` | Envuelve toda la app para que Riverpod pueda gestionar el estado global. Sin esto, ningún provider funciona. |

**¿Por qué el try/catch?**  
Firebase solo está configurado para **Android y Web**. Si alguien ejecuta en iOS, Windows, macOS o Linux, `DefaultFirebaseOptions.currentPlatform` lanza un error. El catch lo atrapa y muestra una pantalla de error en lugar de que la app se cierre.

---

## 2. CMMSApp — Tema y configuración global

```dart
class CMMSApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'CMMS Activos',
      themeMode: themeMode,
      theme: ThemeData.light(/* Material3, GoogleFonts.inter */),
      darkTheme: ThemeData.dark(/* Material3, GoogleFonts.inter */),
      home: const MainMenuPage(),
    );
  }
}
```

| Componente | Detalle |
|------------|---------|
| `themeProvider` | `StateProvider<ThemeMode>` en `core/theme/theme_provider.dart`. Cambia entre claro y oscuro. |
| `theme` | Tema claro: azul (`Colors.blueAccent`), fondo `#F8FAFC`. |
| `darkTheme` | Tema oscuro: cian (`Colors.cyanAccent`), fondo `#0F172A`. |
| `GoogleFonts.interTextTheme` | Tipografía Inter de Google Fonts. |
| `home` | Pantalla de inicio: `MainMenuPage`. |

---

## 3. Menú principal: `MainMenuPage`

Ubicación: `lib/features/home/presentation/views/main_menu_page.dart`

Muestra 4 tarjetas en un grid (2 columnas en móvil, 4 en escritorio):

| Tarjeta | Navega a | Ícono |
|---------|----------|-------|
| Dashboard y Reportes | `DashboardPage` | 📊 |
| Ver Activos | `AssetListPage` | 📦 |
| Crear Categoría | Diálogo emergente | 🏷️ |
| Proveedores de Mantenimiento | `ProviderListPage` | 🔧 |

**¿Cómo se crea una categoría desde el menú?**
1. El usuario toca "Crear Categoría"
2. Aparece un diálogo con un campo de texto
3. El usuario escribe el nombre y toca "Guardar"
4. Se muestra un diálogo de confirmación
5. Si confirma, se llama a `ref.read(categoryViewModelProvider.notifier).addCategory(nombre)`
6. El ViewModel usa el caso de uso `CreateCategoryUseCase` para guardar en Firestore

---

## 4. Arquitectura completa (Clean Architecture)

Cada feature con CRUD sigue esta estructura:

```
lib/features/<nombre>/
├── domain/
│   ├── entities/        → Modelos de datos puros
│   ├── repositories/    → Interfaces abstractas (contratos)
│   └── usecases/        → 1 clase por operación
├── data/
│   ├── models/          → Serialización Firestore
│   ├── datasources/     → Llamadas reales a Firebase
│   └── repositories/    → Implementación de los contratos
└── presentation/
    ├── providers/       → Cableado de dependencias
    ├── viewmodels/      → Estado de la UI
    └── views/           → Pantallas Flutter
```

### 4.1 Domain — El corazón de la app

**`domain/entities/`** — Datos puros sin dependencias externas.

```dart
class Asset {
  final String id;
  final String name;
  final String category;
  // ...

  const Asset({required this.id, required this.name, ...});

  Asset copyWith({String? id, String? name, ...}) {
    return Asset(id: id ?? this.id, name: name ?? this.name, ...);
  }
}
```

- Solo campos `final` y constructor `const`
- `copyWith()` permite modificar copias fácilmente
- No sabe de Firebase, ni de JSON, ni de nada externo

**`domain/repositories/`** — Define QUÉ se puede hacer, no CÓMO.

```dart
abstract class AssetRepository {
  Future<Either<Failure, List<Asset>>> getAssets();
  Future<Either<Failure, void>> createAsset(Asset asset);
  Future<Either<Failure, void>> updateAsset(Asset asset);
  Future<Either<Failure, void>> deleteAsset(String id);
  Future<Either<Failure, Asset>> getAssetById(String id);
}
```

Usa `Either<Failure, T>` de la librería `fpdart`:
- `Right(valor)` → operación exitosa
- `Left(Failure)` → operación fallida

`Failure` es una clase abstracta:
```dart
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure { ... }
class CacheFailure extends Failure { ... }
```

**`domain/usecases/`** — Un caso de uso = una operación.

```dart
// Sin parámetros
class GetAssetsUseCase implements UseCase<List<Asset>, NoParams> {
  final AssetRepository repository;
  GetAssetsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Asset>>> call(NoParams params) {
    return repository.getAssets();
  }
}

// Con parámetros
class CreateAssetUseCase implements UseCase<void, Asset> {
  final AssetRepository repository;
  CreateAssetUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Asset params) {
    return repository.createAsset(params);
  }
}
```

- `UseCase<Type, Params>` es la interfaz genérica en `core/usecases/usecase.dart`
- `NoParams` se usa cuando no hay parámetros
- El caso de uso simplemente delega al repositorio

### 4.2 Data — La implementación concreta

**`data/models/`** — Extiende la entidad y agrega serialización.

```dart
class AssetModel extends Asset {
  AssetModel({required super.id, required super.name, ...});

  // Desde Firestore a Modelo
  factory AssetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AssetModel(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Sin Categoría',
      lastMaintenanceDate:
        (data['lastMaintenanceDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // De Modelo a Firestore
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'lastMaintenanceDate': Timestamp.fromDate(lastMaintenanceDate),
    };
  }

  // De Entidad pura a Modelo
  factory AssetModel.fromEntity(Asset asset) {
    return AssetModel(id: asset.id, name: asset.name, ...);
  }
}
```

**`data/datasources/`** — La comunicación real con Firestore.

```dart
class AssetRemoteDataSourceImpl implements AssetRemoteDataSource {
  final FirebaseFirestore firestore;

  Future<List<AssetModel>> getAssets() async {
    final snapshot = await firestore.collection('assets').get();
    return snapshot.docs
      .map((doc) => AssetModel.fromFirestore(doc))
      .toList();
  }

  Future<void> createAsset(AssetModel asset) async {
    if (asset.id.isEmpty) {
      // Nuevo: Firestore genera el ID
      await firestore.collection('assets').add(asset.toJson());
    } else {
      // Existente: usamos el ID que ya tiene
      await firestore.collection('assets').doc(asset.id).set(asset.toJson());
    }
  }

  Future<void> updateAsset(AssetModel asset) async {
    await firestore.collection('assets').doc(asset.id).update(asset.toJson());
  }

  Future<void> deleteAsset(String id) async {
    await firestore.collection('assets').doc(id).delete();
  }
}
```

Colecciones de Firestore:

| Colección | Feature | Propósito |
|-----------|---------|-----------|
| `assets` | assets | Activos/equipos |
| `categories` | categories | Categorías de activos |
| `maintenance` | maintenance | Órdenes de mantenimiento |
| `providers` | providers | Proveedores de servicio |

**`data/repositories/`** — Implementa la interfaz del dominio.

```dart
class AssetRepositoryImpl implements AssetRepository {
  final AssetRemoteDataSource remoteDataSource;

  Future<Either<Failure, List<Asset>>> getAssets() async {
    try {
      final remoteAssets = await remoteDataSource.getAssets();
      return Right(remoteAssets);  // ✅ Éxito
    } catch (e) {
      return Left(ServerFailure(e.toString()));  // ❌ Error
    }
  }
  // ...
}
```

Patrón: try/catch → `Right` / `Left(ServerFailure(...))`

### 4.3 Presentation — La interfaz de usuario

**`presentation/providers/`** — Cablea las dependencias.

```dart
// 1. Firebase (instancia única)
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// 2. Data Source
final assetRemoteDataSourceProvider = Provider<AssetRemoteDataSource>((ref) {
  return AssetRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

// 3. Repository
final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return AssetRepositoryImpl(ref.watch(assetRemoteDataSourceProvider));
});

// 4. Use Cases
final getAssetsUseCaseProvider = Provider<GetAssetsUseCase>((ref) {
  return GetAssetsUseCase(ref.watch(assetRepositoryProvider));
});
final createAssetUseCaseProvider = Provider<CreateAssetUseCase>((ref) { ... });
final updateAssetUseCaseProvider = Provider<UpdateAssetUseCase>((ref) { ... });
final deleteAssetUseCaseProvider = Provider<DeleteAssetUseCase>((ref) { ... });
```

Cadena de dependencias:

```
firestore → data source → repository → use case
```

**Importante**: `firestoreProvider` se declara en `assets/presentation/providers/asset_providers.dart`, pero otros features lo importan desde allí. Por ejemplo:

```dart
// En categories/presentation/providers/category_providers.dart
import '../../../../features/assets/presentation/providers/asset_providers.dart';
```

**`presentation/viewmodels/`** — Gestiona el estado de la pantalla.

```dart
// Estado
class AssetState {
  final bool isLoading;
  final List<Asset> assets;
  final String? errorMessage;

  const AssetState({
    this.isLoading = false,
    this.assets = const [],
    this.errorMessage,
  });

  AssetState copyWith({bool? isLoading, List<Asset>? assets, String? errorMessage}) {
    return AssetState(
      isLoading: isLoading ?? this.isLoading,
      assets: assets ?? this.assets,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ViewModel
class AssetViewModel extends Notifier<AssetState> {
  @override
  AssetState build() {
    Future.microtask(() => loadAssets());  // Carga inicial
    return const AssetState();
  }

  Future<void> loadAssets() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final result = await ref.read(getAssetsUseCaseProvider)(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (assets) => state = state.copyWith(isLoading: false, assets: assets),
    );
  }

  Future<void> addAsset(Asset asset) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final result = await ref.read(createAssetUseCaseProvider)(asset);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadAssets(),  // Recarga la lista después de crear
    );
  }

  Future<void> editAsset(Asset asset) async { ... }
  Future<void> removeAsset(String id) async { ... }
}

final assetViewModelProvider = NotifierProvider<AssetViewModel, AssetState>(() {
  return AssetViewModel();
});
```

Ciclo de vida del ViewModel:
1. Se crea → `build()` se ejecuta → llama a `loadAssets()` con `Future.microtask`
2. `loadAssets()`: marca loading, ejecuta el caso de uso, procesa el resultado
3. Cuando el resultado llega, actualiza `state`
4. Riverpod detecta el cambio y notifica a los widgets que escuchan

**`presentation/views/`** — Las pantallas.

```dart
class AssetListPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetState = ref.watch(assetViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Activos')),
      body: assetState.isLoading
        ? const CircularProgressIndicator()
        : assetState.errorMessage != null
          ? Text('Error: ${assetState.errorMessage}')
          : ListView.builder(
              itemCount: assetState.assets.length,
              itemBuilder: (context, index) {
                final asset = assetState.assets[index];
                return Card(
                  child: ListTile(
                    title: Text(asset.name),
                    subtitle: Text(asset.category),
                    trailing: Row(
                      children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: edit),
                        IconButton(icon: const Icon(Icons.delete), onPressed: delete),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
```

- `ref.watch(provider)` → escucha cambios y reconstruye el widget automáticamente
- `ref.read(provider.notifier)` → accede al ViewModel para ejecutar acciones

---

## 5. Features completas vs parciales

### Features con CRUD completo (data/domain/presentation):

| Feature | Entidad | Colección Firestore |
|---------|---------|-------------------|
| `assets` | Asset | `assets` |
| `categories` | Category | `categories` |
| `maintenance` | MaintenanceJob | `maintenance` |
| `providers` | MaintenanceProvider | `providers` |

### Features solo vista (solo presentation/views):

| Feature | Archivo |
|---------|---------|
| `home` | `main_menu_page.dart` |
| `dashboard` | `dashboard_page.dart` |

---

## 6. Flujo completo: Crear un activo

Paso a paso:

1. **Usuario toca "Ver Activos"** en el menú principal
2. **Se abre `AssetListPage`**, que muestra la lista de activos
3. **Usuario toca el botón +** en la AppBar
4. **Se abre un diálogo** con campos: nombre, categoría, modelo, ubicación
5. **Usuario selecciona una categoría** del dropdown (debe haber categorías creadas primero)
6. **Usuario toca "Guardar"**
7. **Aparece un diálogo de confirmación** ("¿Estás seguro?")
8. **Si confirma**:
   ```
   AssetListPage → AssetViewModel.addAsset(asset)
     → state.isLoading = true
     → CreateAssetUseCase.call(asset)
       → AssetRepositoryImpl.createAsset(asset)
         → AssetRemoteDataSourceImpl.createAsset(model)
           → firestore.collection('assets').add(json)
         ← Right(null)
       ← Right(null)
     ← Right(null)
     → loadAssets() (recarga la lista)
     → state.isLoading = false, state.assets = [...]
   ```
9. **La UI se actualiza automáticamente** porque Riverpod notifica al widget

---

## 7. Features: Dashboard

`lib/features/dashboard/presentation/views/dashboard_page.dart`

Actualmente es una página de dashboard que muestra:
- Resumen de activos por estado
- Próximos mantenimientos
- Reportes (PDF)

Usa la librería `pdf` y `printing` para generar reportes.

---

## 8. Firebase: configuración y despliegue

### Archivos importantes

| Archivo | Propósito |
|---------|-----------|
| `lib/firebase_options.dart` | Configuración Firebase (GENERADO, no editar a mano) |
| `firebase.json` | Configuración del proyecto Firebase |
| `firestore.rules` | Reglas de seguridad (abiertas en dev) |
| `firestore.indexes.json` | Índices compuestos (vacío por ahora) |
| `.firebaserc` | Proyecto por defecto: `flutter-test-c7861` |

### Comandos

```bash
# Instalar dependencias
flutter pub get

# Analizar código
flutter analyze

# Ejecutar tests
flutter test

# Ejecutar la app
flutter run

# Construir para web
flutter build web

# Regenerar firebase_options.dart
flutterfire configure

# Desplegar a Firebase
firebase deploy --only hosting,firestore:rules
```

### Reglas de Firestore (solo dev)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**⚠️ No usar en producción** — estas reglas permiten lectura/escritura a cualquiera.

### Plataformas soportadas

| Plataforma | Estado |
|------------|--------|
| Android | ✅ Configurado |
| Web | ✅ Configurado |
| iOS | ❌ Lanza error |
| macOS | ❌ Lanza error |
| Windows | ❌ Lanza error |
| Linux | ❌ Lanza error |

---

## 9. Añadir un nuevo feature con CRUD

Si quieres agregar una nueva entidad (ej: "Ubicaciones"), sigue estos pasos:

### 9.1 Crear la estructura de carpetas

```
lib/features/locations/
├── domain/
│   ├── entities/
│   │   └── location.dart
│   ├── repositories/
│   │   └── location_repository.dart
│   └── usecases/
│       ├── create_location_usecase.dart
│       └── get_locations_usecase.dart
├── data/
│   ├── models/
│   │   └── location_model.dart
│   ├── datasources/
│   │   └── location_remote_data_source.dart
│   └── repositories/
│       └── location_repository_impl.dart
└── presentation/
    ├── providers/
    │   └── location_providers.dart
    ├── viewmodels/
    │   └── location_viewmodel.dart
    └── views/
        └── location_list_page.dart
```

### 9.2 Implementar cada capa

**Entity** (`location.dart`):
```dart
class Location {
  final String id;
  final String name;
  const Location({required this.id, required this.name});
  Location copyWith({String? id, String? name}) => Location(id: id ?? this.id, name: name ?? this.name);
}
```

**Repository interface** (`location_repository.dart`):
```dart
abstract class LocationRepository {
  Future<Either<Failure, List<Location>>> getLocations();
  Future<Either<Failure, void>> createLocation(Location location);
}
```

**Use case** (`get_locations_usecase.dart`):
```dart
class GetLocationsUseCase implements UseCase<List<Location>, NoParams> {
  final LocationRepository repository;
  GetLocationsUseCase(this.repository);
  @override
  Future<Either<Failure, List<Location>>> call(NoParams params) => repository.getLocations();
}
```

**Model** (`location_model.dart`):
```dart
class LocationModel extends Location {
  LocationModel({required super.id, required super.name});
  factory LocationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LocationModel(id: doc.id, name: data['name'] ?? '');
  }
  Map<String, dynamic> toJson() => {'name': name};
  factory LocationModel.fromEntity(Location location) => LocationModel(id: location.id, name: location.name);
}
```

**Data source** (`location_remote_data_source.dart`):
```dart
class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final FirebaseFirestore firestore;
  LocationRemoteDataSourceImpl(this.firestore);

  Future<List<LocationModel>> getLocations() async {
    final snapshot = await firestore.collection('locations').get();
    return snapshot.docs.map((doc) => LocationModel.fromFirestore(doc)).toList();
  }

  Future<void> createLocation(LocationModel location) async {
    await firestore.collection('locations').add(location.toJson());
  }
}
```

**Repository impl** (`location_repository_impl.dart`):
```dart
class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;
  LocationRepositoryImpl(this.remoteDataSource);

  Future<Either<Failure, List<Location>>> getLocations() async {
    try {
      return Right(await remoteDataSource.getLocations());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> createLocation(Location location) async {
    try {
      await remoteDataSource.createLocation(LocationModel.fromEntity(location));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
```

**Providers** (`location_providers.dart`):
```dart
final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>((ref) {
  return LocationRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(ref.watch(locationRemoteDataSourceProvider));
});

final getLocationsUseCaseProvider = Provider<GetLocationsUseCase>((ref) {
  return GetLocationsUseCase(ref.watch(locationRepositoryProvider));
});

final createLocationUseCaseProvider = Provider<CreateLocationUseCase>((ref) {
  return CreateLocationUseCase(ref.watch(locationRepositoryProvider));
});
```

**ViewModel** (`location_viewmodel.dart`):
```dart
class LocationState {
  final bool isLoading;
  final List<Location> locations;
  final String? errorMessage;
  const LocationState({this.isLoading = false, this.locations = const [], this.errorMessage});
  LocationState copyWith({bool? isLoading, List<Location>? locations, String? errorMessage}) => LocationState(
    isLoading: isLoading ?? this.isLoading,
    locations: locations ?? this.locations,
    errorMessage: errorMessage ?? this.errorMessage,
  );
}

class LocationViewModel extends Notifier<LocationState> {
  @override
  LocationState build() {
    Future.microtask(() => loadLocations());
    return const LocationState();
  }

  Future<void> loadLocations() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final result = await ref.read(getLocationsUseCaseProvider)(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (locations) => state = state.copyWith(isLoading: false, locations: locations),
    );
  }

  Future<void> addLocation(String name) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final result = await ref.read(createLocationUseCaseProvider)(Location(id: '', name: name));
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (_) => loadLocations(),
    );
  }
}

final locationViewModelProvider = NotifierProvider<LocationViewModel, LocationState>(() => LocationViewModel());
```

**View** (`location_list_page.dart`):
```dart
class LocationListPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(locationViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ubicaciones')),
      body: state.isLoading
        ? const CircularProgressIndicator()
        : ListView.builder(
            itemCount: state.locations.length,
            itemBuilder: (_, i) => ListTile(title: Text(state.locations[i].name)),
          ),
    );
  }
}
```

---

## 10. Resumen de dependencias principales

| Paquete | Versión | Propósito |
|---------|---------|-----------|
| `flutter_riverpod` | 3.3.1 | Manejo de estado |
| `cloud_firestore` | 6.4.1 | Base de datos Firestore |
| `firebase_core` | 4.9.0 | Firebase core |
| `fpdart` | 1.2.0 | Either, Option (functional programming) |
| `google_fonts` | 8.1.0 | Tipografía Inter |
| `pdf` | 3.12.0 | Generar PDFs |
| `printing` | 5.14.3 | Imprimir PDFs |
| `flutter_lints` | 6.0.0 | Linter |
| `flutterfire_cli` | 1.3.2 | CLI para configurar Firebase |
| `cupertino_icons` | 1.0.8 | Íconos iOS |

---

## 11. Diagrama de flujo general

```
main.dart
  │
  ├─ Firebase.initializeApp()
  │    │
  │    └─ firebase_options.dart (generado por flutterfire configure)
  │         ├─ apiKey, appId, projectId
  │         ├─ Android
  │         └─ Web
  │
  └─ ProviderScope
       │
       └─ CMMSApp (MaterialApp)
            │
            ├─ themeProvider (claro/oscuro)
            │
            └─ MainMenuPage (grid de 4 opciones)
                 │
                 ├── AssetListPage
                 │    ├── AssetViewModel (estado)
                 │    ├── GetAssetsUseCase, CreateAssetUseCase, etc.
                 │    ├── AssetRepositoryImpl
                 │    ├── AssetRemoteDataSourceImpl → collection('assets')
                 │    └── AssetModel (serialización)
                 │
                 ├── DashboardPage
                 │    └── Vista estática con resúmenes y PDF
                 │
                 ├── Diálogo "Crear Categoría"
                 │    ├── CategoryViewModel
                 │    ├── CreateCategoryUseCase
                 │    ├── CategoryRepositoryImpl
                 │    ├── CategoryRemoteDataSourceImpl → collection('categories')
                 │    └── CategoryModel
                 │
                 └── ProviderListPage
                      ├── ProviderViewModel
                      ├── GetProvidersUseCase, CreateProviderUseCase
                      ├── ProviderRepositoryImpl
                      ├── ProviderRemoteDataSourceImpl → collection('providers')
                      └── MaintenanceProviderModel
```

---

## 12. Reglas para mantener el código

1. **No modificar `firebase_options.dart` a mano** — usar `flutterfire configure`
2. **Entidad pura**: sin imports de Firebase ni Flutter
3. **Modelo extiende entidad**: agregar `fromFirestore`, `toJson`, `fromEntity`
4. **Caso de uso**: una sola operación, sin lógica adicional
5. **RepositoryImpl**: try/catch → `Right` / `Left(ServerFailure(...))`
6. **ViewModel**: `Notifier<State>` con `copyWith`, usar `ref.read(provider)` para ejecutar
7. **Vista**: `ConsumerWidget` con `ref.watch(provider)` para escuchar cambios
8. **FirestoreProvider**: siempre importar desde `assets/presentation/providers/asset_providers.dart`
