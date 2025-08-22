## stack:
flutter
freezed
go_router
provider
fpdart

## project architecture:
three-layer architecture with MVVM ui
routing with `go_router`
inject viewmodels in `GoRoute`'s `build` method
use DI and singletones with provider where appropriate
all errors from data/domain layers and from viewmodel are passed as `Either`s `left()` and as a subclass of a sealed error class.
This sealed subclasses may contain attributes.
While fetching data from repo implement simple load/data/error hadnling in view model as separate attributes and simple ListenableBuilder in View that reacts on ViewModel change and renders conditionally different stuff on load, data or error.
Error is a one of a sealed class subclasses and should be switch-cased in UI with a private method and classes should be mapped to concrete UI message and rendered.

## project structure:
```
lib/
├── data
│   ├── models
│   │   ├── user_get_request
│   │   │   ├── user_get_request.dart
│   │   │   ├── user_get_request.freezed.dart
│   │   │   ├── user_get_request.g.dart
│   ├── repositories
│   │   ├── feature
│   │   │   ├── feature_repository.dart
│   │   │   ├── feature_repository_local.dart
│   │   │   ├── feature_repository_remote.dart
│   ├── services
│
├── domain
│   ├── models
│   ├── use_cases
│   │   ├── feature
│   │   │   ├── get_user_use_case.dart
│
├── ui
│   ├── feature_1
│   │   ├── view_model
│   │   │   ├── feature_view_model.dart
│   │   ├── widgets
│   │   │   ├── feature_screen.dart
```

## about app
sales order app with routes:
`/` - home screen with cards for that redirect to concrete apps
`/sales-order` - main and only app to implement 

## `/sales-order`-app
has master list on the left and detail page on the right
loads dummy cached orders from repository
shows them in the master list
detail page is firstly empty with placeholder `select an order`
user can create new or select sales order from the master list
on the right he can see infos, change them and save.
if trying to leave to the `/` or create new or open another sales order on unsaved changes - ask if to discard - use PopScope<T>, not WillPopScope for this! 
order has creation date and customer name

## important
1. implement full flutter app and return only code in one batch
1. consider clean separation of concerns, readability and DRY
