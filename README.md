# Mini E-commerce

A full-stack e-commerce application with a Spring Boot backend and Flutter mobile frontend.

## Tech Stack

### Backend
- **Java 17** - Programming language
- **Spring Boot 3.2** - Application framework
- **Spring Security + JWT** - Authentication
- **Spring Data JPA** - Database ORM
- **PostgreSQL** - Database
- **Maven** - Build tool

### Frontend
- **Flutter 3.x** - Cross-platform framework
- **Provider** - State management
- **Dio** - HTTP client
- **GoRouter** - Navigation
- **SharedPreferences** - Local storage
- **Material 3** - UI components

### Infrastructure
- **Docker & Docker Compose** - Containerization

## Project Structure

```
mini-ecommerce/
├── backend/                    # Spring Boot API
│   ├── src/main/java/
│   │   └── com/miniecommerce/ecommerce/
│   │       ├── config/         # Security & data config
│   │       ├── controller/     # REST controllers
│   │       ├── dto/            # Request/Response DTOs
│   │       ├── exception/      # Exception handlers
│   │       ├── model/          # JPA entities
│   │       ├── repository/     # Database repositories
│   │       ├── security/       # JWT service & filter
│   │       └── service/        # Business logic
│   ├── Dockerfile
│   └── pom.xml
├── flutter_app/                # Flutter Frontend
│   ├── lib/
│   │   ├── config/             # API config, theme, routes
│   │   ├── models/             # Data models
│   │   ├── providers/          # State management
│   │   ├── repositories/       # API calls
│   │   ├── screens/            # UI screens
│   │   └── widgets/            # Reusable components
│   ├── test/                   # Unit & widget tests
│   └── pubspec.yaml
├── docker-compose.yml
├── .env.example
└── README.md
```

## Getting Started

### Prerequisites

- Java 17 or higher
- Maven 3.8+
- Flutter SDK 3.x
- PostgreSQL 15+ (or Docker)

### Option 1: Running with Docker (Recommended)

1. **Copy environment file**
   ```bash
   cp .env.example .env
   ```

2. **Start all services**
   ```bash
   docker-compose up -d
   ```

3. **View logs**
   ```bash
   docker-compose logs -f backend
   ```

4. **Stop services**
   ```bash
   docker-compose down
   ```

The API will be available at `http://localhost:8080`

### Option 2: Running Locally

#### Backend

1. **Start PostgreSQL** (ensure it's running on port 5432)

2. **Configure database connection** in `backend/src/main/resources/application.yml`:
   ```yaml
   spring:
     datasource:
       url: jdbc:postgresql://localhost:5432/miniecommerce_db
       username: your_username
       password: your_password
   ```

3. **Build and run**
   ```bash
   cd backend
   ./mvnw spring-boot:run
   ```

#### Flutter App

1. **Configure API URL** in `flutter_app/.env`:
   ```
   API_BASE_URL=http://localhost:8080
   ```

   For Android emulator, use:
   ```
   API_BASE_URL=http://10.0.2.2:8080
   ```

2. **Get dependencies**
   ```bash
   cd flutter_app
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## API Endpoints

### Authentication
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/auth/register` | - | Register new user |
| POST | `/api/auth/login` | - | Login, get JWT token |

### Products
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/products` | - | List products (paginated) |
| GET | `/api/products?search=` | - | Search products |
| POST | `/api/products` | Admin | Create product |

### Orders
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/orders` | User | Place order |
| GET | `/api/orders/me` | User | User's orders (paginated) |

### Admin
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/admin/orders` | Admin | All orders (paginated) |
| GET | `/api/admin/low-stock` | Admin | Products with stock < 5 |

## Features

### User Features
- User registration and login
- Browse product catalog with grid view
- Search and filter products
- View product details with variants
- Shopping cart with quantity controls
- Apply coupon codes
- Multi-step checkout flow
- Order history and tracking
- Wishlist functionality

### Admin Features
- Dashboard with statistics
- Product management (CRUD)
- Category and brand management
- Order management
- Coupon management
- Banner management
- Low stock alerts

### Additional Features
- **Dark Mode** - Toggle between light/dark themes
- **Internationalization** - English and Arabic support
- **Pull to Refresh** - Refresh content easily
- **Infinite Scroll** - Paginated product lists
- **Image Gallery** - Product image carousel

## State Management

This project uses **Provider** for state management. Provider was chosen because:

1. **Official recommendation** - It's the recommended state management solution by Flutter team
2. **Simplicity** - Easy to understand and implement
3. **Performance** - Efficient rebuilds with selective listening
4. **Integration** - Works seamlessly with Flutter's widget tree
5. **Testability** - Easy to mock and test providers

### Provider Structure
- `AuthProvider` - Authentication state, JWT token management
- `CartProvider` - Shopping cart state, calculations, persistence
- `ProductProvider` - Product listing, search, pagination
- `OrderProvider` - Order creation and history
- `WishlistProvider` - Wishlist management
- `ThemeProvider` - Light/dark theme toggle

## Testing

Run all tests:
```bash
cd flutter_app
flutter test
```

### Test Coverage
- **Unit Tests**: Cart logic, calculations, quantity management
- **Widget Tests**: ProductCard display, cart interactions, model serialization

## Environment Variables

### Backend (.env)
```
POSTGRES_USER=miniecommerce
POSTGRES_PASSWORD=your-secure-password
POSTGRES_DB=miniecommerce_db
JWT_SECRET=your-256-bit-secret
```

### Flutter (.env)
```
API_BASE_URL=http://localhost:8080
```

## Default Users

The backend seeds these users on startup:

| Email | Password | Role |
|-------|----------|------|
| admin@gmail.com | admin123 | ADMIN |
| test@gmail.com | test123 | USER |

## License

This project was created as a technical assessment task.
