# Code Style and Conventions
- **State Management**: Uses standard `StatefulWidget` and `setState`.
- **UI Components**: Screens are organized in `lib/screens`, reusable widgets in `lib/widgets`.
- **Constants**: Global constants for themes, colors, and paddings are stored in `lib/utils/const.dart`.
- **Data Persistence**: `StorageService` in `lib/utils/storage_service.dart` handles saving and loading data via `shared_preferences`.
- **Models**: Data models are defined in `lib/models/`.
- **Naming**: Follows standard Dart/Flutter naming conventions (camelCase for variables/methods, PascalCase for classes).
