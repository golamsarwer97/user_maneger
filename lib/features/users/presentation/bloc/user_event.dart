part of 'user_bloc.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object> get props => [];
}

class FetchUsers extends UserEvent {
  final bool isRefresh;

  const FetchUsers({this.isRefresh = false});

  @override
  List<Object> get props => [isRefresh];
}

class SearchUser extends UserEvent {
  final String query;

  const SearchUser(this.query);

  @override
  List<Object> get props => [query];
}

class RefreshUsers extends UserEvent {
  const RefreshUsers();
}

class ClearSearch extends UserEvent {
  const ClearSearch();
}

class ValidateCache extends UserEvent {
  const ValidateCache();
}
