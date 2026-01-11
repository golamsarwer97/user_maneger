# User Manager App

A Flutter mobile application that fetches and displays a list of users from a public API with modern UI, caching, offline support, and robust error handling.

## Features

- **User List Screen**: Display users with names and profile pictures
- **User Detail Screen**: Show detailed user information
- **Search Functionality**: Filter users by name with offline support
- **Pagination**: Infinite scrolling with API pagination
- **Pull to Refresh**: Refresh user list
- **Caching**: Offline data storage using Hive
- **Error Handling**: Comprehensive error scenarios coverage
- **Modern UI**: Clean design with animations and splash screen
- **Responsive Design**: Works on different screen sizes

## Tech Stack

- **State Management**: BLoC & Cubit
- **Architecture**: Clean Architecture
- **Networking**: Dio with interceptors
- **Local Storage**: Hive
- **Dependency Injection**: GetIt


## Architecture

The app follows Clean Architecture with three main layers:

1. **Presentation Layer**: BLoC, Widgets, Pages
2. **Domain Layer**: Entities, Use Cases, Repositories
3. **Data Layer**: Data Sources, Models, Repositories

## Project Structure
