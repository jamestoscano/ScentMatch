# ScentMatch

ScentMatch is a Flutter application that helps users discover fragrances based on their personal collections. Users can search for fragrances, view scent profiles, manage their collections, and receive personalized recommendations.

Recommendations use a weighted similarity algorithm comparing fragrance notes (70%) and fragrance families (30%).

## Features

- **Fragrance Discovery:** Search for fragrances using the Scento Perfume API.
- **Fragrance Details:** View fragrance brands, scent families, and fragrance notes.
- **My Collection:** Add and remove fragrances you currently own.
- **Personalized Recommendations:** Generate ranked fragrance suggestions based on your collection.
- **Wishlist:** Save recommended fragrances for future reference.

## Architecture

ScentMatch follows the **Model-View-ViewModel (MVVM)** architecture.

### Models

- `Fragrance`: Stores fragrance information, including name, brand, notes, family, and slug.
- `Recommendation`: Stores a recommended fragrance, similarity score, and matching characteristics.

### Views

- `DiscoverScreen`
- `FragranceDetailsScreen`
- `CollectionScreen`
- `RecommendationsScreen`
- `WishlistScreen`

### ViewModels

- `FragranceViewModel`: Manages fragrance searches, details, and loading/error states.
- `CollectionViewModel`: Manages the user's fragrance collection.
- `RecommendationViewModel`: Coordinates recommendation generation and exposes recommendation state.
- `WishlistViewModel`: Manages saved wishlist fragrances.

### Services

- `FragranceApiService`: Retrieves fragrance information from the Scento API.
- `RecommendationService`: Calculates and ranks fragrance similarity scores.

### MVVM Diagram

```mermaid
flowchart TD
    A[Flutter Views] --> B[Provider / ViewModels]
    B --> C[Fragrance Models]
    B --> D[Fragrance API Service]
    B --> E[Recommendation Service]
    D --> F[Scento Perfume API]
    E --> C
```

## API Integration

ScentMatch integrates with the [Scento Perfume API](https://www.scento.com/) to retrieve fragrance data.

The application uses asynchronous HTTP requests to search fragrances, retrieve detailed fragrance profiles, and identify related fragrances.

The interface handles loading, empty-result, and error states.


## Technology Stack Used

- Flutter and Dart
- Provider (state management)
- HTTP package (REST API integration)
- Material Design 3
- Scento Perfume API

## Getting Started

### Installation

**Prerequisites:** Flutter SDK and Google Chrome.

Clone the repository and navigate to the project directory:

```bash
git clone https://github.com/jamestoscano/ScentMatch.git
cd ScentMatch
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

## Screenshots

![Discover Page](SMDiscover.png)

![Details Page](SMDetails.png)

![Recommendations Page](SMRecommendation.png) 




Developed as a final project for UI Design Methodology at the University of Pittsburgh.
