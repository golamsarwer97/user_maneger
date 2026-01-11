part of 'user_bloc.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoadingMore extends UserState {
  final List<User> users;

  const UserLoadingMore({required this.users});

  @override
  List<Object> get props => [users];
}

class UserSearching extends UserState {
  final List<User> users;

  const UserSearching({required this.users});

  @override
  List<Object> get props => [users];
}

class UserLoaded extends UserState {
  final List<User> users;
  final bool hasReachedMax;
  final String searchQuery;

  const UserLoaded({
    required this.users,
    required this.hasReachedMax,
    required this.searchQuery,
  });

  @override
  List<Object> get props => [users, hasReachedMax, searchQuery];
}

class UserSearchSuccess extends UserState {
  final List<User> users;
  final String query;

  const UserSearchSuccess({
    required this.users,
    required this.query,
  });

  @override
  List<Object> get props => [users, query];
}

class UserEmpty extends UserState {}

class UserSearchEmpty extends UserState {
  final String query;

  const UserSearchEmpty({required this.query});

  @override
  List<Object> get props => [query];
}

class UserError extends UserState {
  final String message;

  const UserError(this.message);

  @override
  List<Object> get props => [message];
}
