# CineTrack

**Discover. Watch. Track.**

## CSC 680 Final Project

### Team Members

- G Cannon — Individual Developer

### Project Description

CineTrack is a native iOS application designed to help users discover movies, organize their personal watchlists, and keep track of movies they have watched.

The application integrates with The Movie Database (TMDB) API to retrieve movie information, including posters, descriptions, release dates, ratings, trailers, and recommendations. Users can browse popular and trending movies, explore upcoming releases, search for specific titles, view detailed movie information, and save movies to their personal watchlist.

CineTrack uses SwiftUI to create an intuitive user interface and SwiftData to persist user information locally. The application features a custom purple and lime green color palette inspired by Scooby-Doo.

### Application Screenshots

#### Launch and Discovery

| Splash Screen | Discover | Genre Filtering |
|---|---|---|
| <img src="screenshots/splash.png" width="220"> | <img src="screenshots/discover.png" width="220"> | <img src="screenshots/genres.png" width="220"> |

#### Search and Movie Details

| Movie Search | Movie Details |
|---|---|
| <img src="screenshots/search.png" width="250"> | <img src="screenshots/movie-details.png" width="250"> |

#### Watchlist and About

| Watchlist | About CineTrack |
|---|---|
| <img src="screenshots/watchlist.png" width="250"> | <img src="screenshots/about.png" width="250"> |

### Must-Have Features

- [x] Browse popular and trending movies.
- [x] Search for movies by title.
- [x] View detailed movie information.
- [x] Add and remove movies from a personal watchlist.
- [x] Mark movies as watched.
- [x] Give watched movies a personal rating.
- [x] Save watchlist and rating information between app launches.
- [x] Navigate between multiple screens.

### Nice-to-Have Features

- [x] Filter movies by genre.
- [x] Watch movie trailers.
- [ ] Receive personalized movie recommendations.
- [x] View movie-watching statistics.
- [ ] Write personal movie reviews.
- [ ] Support light and dark appearance modes.

### Additional Implemented Features

- [x] Featured movie display.
- [x] Upcoming movie releases.
- [x] Related movie recommendations through TMDB.
- [x] Suggested movie searches.
- [x] Debounced search requests.
- [x] Watchlist filtering by watched and unwatched status.
- [x] Watchlist sorting by title, date added, and ratings.
- [x] Average personal rating statistics.
- [x] Memory and disk image caching.
- [x] Automatic image loading retries.
- [x] Loading, error, and empty states.
- [x] Custom application icon.
- [x] Animated branded splash screen.
- [x] Custom dark appearance and color palette.
- [x] About screen with developer information and TMDB attribution.
- [x] Secure API configuration template.

### Project Wireframes

The following wireframes were created during the initial planning and design phase of CineTrack. They illustrate the proposed application layout, navigation, and core user interactions before implementation.

<p align="center">
  <img src="wireframes/wireframes.png" width="100%" alt="CineTrack Project Wireframes">
</p>

The final application builds upon these initial wireframes with additional features, improved visual styling, and enhanced functionality.

### Development Hours and Responsibilities

CineTrack was developed as an individual final project. G Cannon was responsible for all aspects of project planning, design, implementation, testing, and documentation.

| Task / Feature | Estimated Hours | Assigned Developer |
|---|---:|---|
| Project planning and wireframes | 2 | G Cannon |
| Xcode project setup and architecture | 1 | G Cannon |
| TMDB API integration | 3 | G Cannon |
| Discover screen | 3 | G Cannon |
| Movie search | 2 | G Cannon |
| Movie details | 3 | G Cannon |
| Watchlist and SwiftData persistence | 3 | G Cannon |
| Watched status and personal ratings | 2 | G Cannon |
| Additional features | 2 | G Cannon |
| UI design and branding | 1 | G Cannon |
| Testing and debugging | 1 | G Cannon |
| Documentation and submission | 1 | G Cannon |
| **Total** | **24** | **G Cannon** |

### Technologies

| Technology | Purpose |
|---|---|
| Swift | Primary programming language |
| SwiftUI | Native iOS user interface |
| SwiftData | Persistent local data storage |
| TMDB API | Movie information and discovery |
| URLSession | Asynchronous networking |
| Codable | JSON decoding |
| MVVM | Application architecture |
| NSCache | In-memory image caching |
| FileManager | Disk-based image caching |
| CryptoKit | Image cache filename hashing |
| Xcode | Development environment |
| Git and GitHub | Version control |

### Project Goals

The goal of CineTrack is to provide users with a convenient way to discover and organize movies while demonstrating skills in iOS development, API integration, data persistence, asynchronous programming, and user interface design.

### Application Architecture

CineTrack follows the Model-View-ViewModel (MVVM) architectural pattern to maintain an organized and modular codebase.

- **Models:** Define movie information, API responses, and persistent Watchlist data.
- **Views:** Display application screens and handle user interactions.
- **ViewModels:** Manage application state and asynchronous data retrieval.
- **Services:** Handle API communication and image caching.
- **Components:** Provide reusable user interface elements.
- **Theme:** Centralize application colors and visual styling.

### Project Structure

```text
CineTrack/
├── Models/
│   ├── Movie.swift
│   ├── MovieResponse.swift
│   ├── MovieDetails.swift
│   ├── MovieVideo.swift
│   ├── Genre.swift
│   └── SavedMovie.swift
├── Views/
│   ├── DiscoverView.swift
│   ├── SearchView.swift
│   ├── MovieDetailView.swift
│   ├── WatchlistView.swift
│   ├── SplashView.swift
│   └── AboutView.swift
├── ViewModels/
│   ├── DiscoverViewModel.swift
│   ├── SearchViewModel.swift
│   └── MovieDetailViewModel.swift
├── Components/
│   ├── MovieCard.swift
│   ├── WatchlistRow.swift
│   └── CachedAsyncImage.swift
|   └── PersonalRatingView.swift
|   └── GenreFilterView.swift
├── Services/
│   ├── TMDBService.swift
│   └── ImageCache.swift
├── Theme/
│   └── CineTrackTheme.swift
├── Assets.xcassets/
├── ContentView.swift
├── CineTrackApp.swift
├── LaunchScreen.storyboard
└── Secrets.example.xcconfig
```

### Design System

CineTrack uses a cinematic dark interface with a purple and lime green color palette inspired by Scooby-Doo.

| Color | Hex Code | Purpose |
|---|---|---|
| Primary Purple | `#7542B8` | Application branding |
| Lime Green | `#A8E63D` | Buttons and active elements |
| Dark Background | `#14101D` | Application background |
| Card Background | `#251C35` | Cards and containers |
| Light Purple | `#B99AEF` | Secondary headings and accents |

### Data Persistence

CineTrack uses SwiftData to store Watchlist information locally on the device.

Persisted information includes:

- Saved movie information.
- Date added to the Watchlist.
- Watched and unwatched status.
- Personal movie ratings.

User information persists between application launches without requiring an external database or user account.

### Image Caching

CineTrack implements a reusable image caching system to improve performance and reduce unnecessary network requests.

- In-memory caching using NSCache.
- Disk-based image caching.
- Automatic retry attempts for failed image requests.
- Placeholder images for unavailable movie artwork.

### Installation and Setup

#### Requirements

- macOS with Xcode 16 or newer.
- iOS 17.0 or newer.
- iOS Simulator or compatible physical device.
- Internet connection.
- TMDB API Read Access Token.

#### 1. Clone the Repository

```bash
git clone https://github.com/gthealien/CineTrack.git
cd CineTrack
```

#### 2. Configure the TMDB API

Create an account at https://www.themoviedb.org and obtain an API Read Access Token through your account's API settings.

Copy the provided configuration template:

```bash
cp CineTrack/CineTrack/Secrets.example.xcconfig CineTrack/CineTrack/Secrets.xcconfig
```

Open `Secrets.xcconfig` and replace the placeholder with your API Read Access Token:

```text
TMDB_READ_ACCESS_TOKEN = YOUR_TMDB_READ_ACCESS_TOKEN
```

Do not include quotation marks or the Bearer prefix.

The private configuration file is excluded from version control to protect API credentials.

#### 3. Open the Xcode Project

```bash
open CineTrack/CineTrack.xcodeproj
```

#### 4. Build and Run

1. Select the CineTrack target in Xcode.
2. Select a compatible iOS simulator.
3. Press Command + R to build and launch the application.

### Testing

CineTrack was manually tested using the iOS Simulator.

Testing included:

- [x] Application launch and navigation.
- [x] Movie discovery and genre filtering.
- [x] Movie search functionality.
- [x] Movie details, trailers, and recommendations.
- [x] Watchlist management.
- [x] Personal movie ratings.
- [x] Watchlist filtering and sorting.
- [x] Viewing statistics.
- [x] SwiftData persistence between launches.
- [x] Image loading and caching.
- [x] Network error handling.
- [x] User interface consistency.

### Future Improvements

Potential future improvements include:

- Personalized movie recommendations based on viewing history.
- Personal movie reviews.
- Light mode support.
- User accounts and authentication.
- iCloud Watchlist synchronization.
- Custom movie collections.
- Upcoming movie release notifications.
- Expanded movie-watching statistics.
- Television series tracking.

### Attribution

- Movie information, posters, ratings, trailers, and recommendations are provided through The Movie Database (TMDB) API.
- CineTrack's color palette is inspired by Scooby-Doo.
- The application is built using native Apple frameworks.

This product uses the TMDB API but is not endorsed or certified by TMDB.

[The Movie Database](https://www.themoviedb.org)

### Developer

**G Cannon**

Computer Science — San Francisco State University

CSC 680 — Fall 2026

[GitHub Profile](https://github.com/gthealien)

---

**CineTrack — Discover. Watch. Track.**
