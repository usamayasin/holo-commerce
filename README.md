# 🛍️ Holo Commerce

A modern, feature-rich e-commerce Flutter application built with clean architecture principles and state-of-the-art UI/UX design.

## ✨ Features

- **Product Catalog**: Browse products with beautiful grid/list views
- **Product Details**: Detailed product information with image galleries
- **Shopping Cart**: Add, remove, and manage cart items with quantity controls
- **Theme Support**: Light and dark theme with smooth transitions
- **Offline Support**: Cached data for seamless offline experience
- **Animations**: Lottie animations for enhanced user experience
- **Responsive Design**: Optimized for various screen sizes

## 🏗️ Architecture

### Clean Architecture Pattern

The project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                    # Core utilities and shared components
│   ├── errors/             # Error handling and custom exceptions
│   ├── network/            # API client and network configuration
│   ├── theme/              # Theme management and styling
│   └── widgets/            # Reusable UI components
├── features/               # Feature-based modules
│   ├── product_list/       # Product listing feature
│   ├── product_details/    # Product details feature
│   ├── cart/              # Shopping cart feature
│   └── order_success/     # Order completion feature
└── main.dart              # Application entry point
```

### State Management: BLoC Pattern

**Why BLoC?**
- **Predictable**: Unidirectional data flow makes state changes traceable
- **Testable**: Business logic is separated from UI, making unit testing easier
- **Scalable**: Easy to add new features without affecting existing code
- **Reactive**: UI automatically updates when state changes

**Implementation:**
- `ProductListBloc` - Manages product listing state
- `ProductDetailsBloc` - Handles individual product details
- `CartBloc` - Manages shopping cart operations
- `ThemeService` - Controls app theming (using Provider for simplicity)

### Data Layer Architecture

**Repository Pattern:**
- **Abstract Repository**: Defines contracts for data operations
- **Concrete Implementation**: Handles actual data fetching and caching
- **Data Sources**: Separate remote and local data sources

**Caching Strategy:**
- **Primary**: Remote API (JSONPlaceholder for products)
- **Fallback**: Local SharedPreferences cache
- **Offline-First**: App works seamlessly without internet

## 🎨 Design Choices

### UI/UX Philosophy

**Material Design 3:**
- Modern, accessible design language
- Consistent with Android/iOS design guidelines
- Built-in theming support for light/dark modes

**Custom Components:**
- `ShimmerLoading` - Skeleton loading states
- `QuantityControl` - Reusable quantity selector
- `FloatingCartButton` - Persistent cart access
- `ProductTile` - Consistent product display

### Theme System

**Dynamic Theming:**
- Light and dark theme support
- Persistent theme selection using SharedPreferences
- Smooth theme transitions
- Theme-aware shimmer loading effects

**Color Palette:**
- Primary: Blue (#2196F3)
- Secondary: Green (#4CAF50)
- Error: Red (#F44336)
- Surface: Adaptive based on theme

## 🔧 Technical Implementation

### Dependencies

**Core:**
- `flutter_bloc` - State management
- `provider` - Dependency injection and theme management
- `dio` - HTTP client for API calls
- `shared_preferences` - Local data persistence

**UI/UX:**
- `cached_network_image` - Optimized image loading
- `shimmer` - Loading animations
- `lottie` - Advanced animations
- `json_annotation` - JSON serialization

### API Integration

**Data Source:**
- **Primary**: JSONPlaceholder API (https://jsonplaceholder.typicode.com)
- **Products**: `/products` endpoint
- **Images**: Placeholder images with proper caching

**Error Handling:**
- Network exceptions with user-friendly messages
- Graceful fallback to cached data
- Retry mechanisms for failed requests

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/holo_commerce.git
   cd holo_commerce
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Build for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## 📱 Screenshots

| Light Theme | Dark Theme |
|-------------|------------|
| ![Light Theme](screenshots/light_theme.png) | ![Dark Theme](screenshots/dark_theme.png) |

## 🧪 Testing

### Running Tests

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

### Test Coverage

- **Unit Tests**: BLoC logic, repositories, and utilities
- **Widget Tests**: UI components and screens
- **Integration Tests**: End-to-end user flows

## 🔄 State Management Flow

```mermaid
graph TD
    A[User Action] --> B[UI Event]
    B --> C[BLoC Event]
    C --> D[Business Logic]
    D --> E[Repository]
    E --> F[Data Source]
    F --> G[State Update]
    G --> H[UI Rebuild]
```

## 🎯 Trade-offs & Limitations

### Design Decisions

**✅ Chose BLoC over Riverpod:**
- **Pros**: More explicit state management, better for complex apps
- **Cons**: More boilerplate code, steeper learning curve

**✅ Repository Pattern:**
- **Pros**: Easy to swap data sources, testable
- **Cons**: Additional abstraction layer

**✅ SharedPreferences for Caching:**
- **Pros**: Simple, built-in persistence
- **Cons**: Not suitable for large datasets

### Known Limitations

1. **API Dependency**: Currently uses JSONPlaceholder (demo data)
2. **Image Caching**: Limited by device storage
3. **Offline Sync**: No conflict resolution for concurrent edits
4. **Payment Integration**: Not implemented (demo only)

### Future Improvements

- [ ] Real e-commerce API integration
- [ ] User authentication and profiles
- [ ] Payment gateway integration
- [ ] Push notifications
- [ ] Advanced search and filtering
- [ ] Product reviews and ratings
- [ ] Order history and tracking

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev/) - The amazing UI toolkit
- [JSONPlaceholder](https://jsonplaceholder.typicode.com/) - Demo API
- [Lottie](https://lottiefiles.com/) - Beautiful animations
- [Material Design](https://material.io/) - Design system

---

**Built with ❤️ using Flutter**