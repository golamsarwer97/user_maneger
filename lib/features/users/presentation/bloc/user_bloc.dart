import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_users.dart';
import '../../domain/usecases/search_users.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsers getUsers;
  final SearchUsers searchUsers;

  List<User> allUsers = [];
  int currentPage = 1;
  bool hasReachedMax = false;
  String currentSearchQuery = '';

  UserBloc({
    required this.getUsers,
    required this.searchUsers,
  }) : super(UserInitial()) {
    on<FetchUsers>(_onFetchUsers);
    on<SearchUser>(_onSearchUser);
    on<RefreshUsers>(_onRefreshUsers);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onFetchUsers(
    FetchUsers event,
    Emitter<UserState> emit,
  ) async {
    if (hasReachedMax && !event.isRefresh) return;

    try {
      if (event.isRefresh) {
        currentPage = 1;
        hasReachedMax = false;
        allUsers.clear();
        emit(UserLoading());
      } else if (currentPage == 1) {
        emit(UserLoading());
      } else {
        emit(UserLoadingMore(users: allUsers));
      }

      final result = await getUsers(GetUsersParams(
        page: currentPage,
        perPage: 10,
      ));

      result.fold(
        (failure) {
          if (allUsers.isEmpty) {
            emit(UserError(_mapFailureToMessage(failure)));
          } else {
            emit(UserLoaded(
              users: allUsers,
              hasReachedMax: true,
              searchQuery: currentSearchQuery,
            ));
          }
        },
        (newUsers) {
          if (newUsers.isEmpty) {
            hasReachedMax = true;
            if (allUsers.isEmpty) {
              emit(UserEmpty());
            } else {
              emit(UserLoaded(
                users: allUsers,
                hasReachedMax: true,
                searchQuery: currentSearchQuery,
              ));
            }
          } else {
            // Check if we've reached the last page
            final isLastPage = newUsers.length < 10 || (state is UserLoaded && (state as UserLoaded).hasReachedMax);

            if (!isLastPage) {
              currentPage++;
            }

            allUsers.addAll(newUsers);
            hasReachedMax = isLastPage;

            emit(UserLoaded(
              users: allUsers,
              hasReachedMax: hasReachedMax,
              searchQuery: currentSearchQuery,
            ));
          }
        },
      );
    } catch (_) {
      if (allUsers.isEmpty) {
        emit(const UserError('An unknown error occurred'));
      } else {
        emit(UserLoaded(
          users: allUsers,
          hasReachedMax: true,
          searchQuery: currentSearchQuery,
        ));
      }
    }
  }

  Future<void> _onSearchUser(
    SearchUser event,
    Emitter<UserState> emit,
  ) async {
    currentSearchQuery = event.query;

    if (event.query.isEmpty) {
      emit(UserLoaded(
        users: allUsers,
        hasReachedMax: false,
        searchQuery: '',
      ));
      return;
    }

    emit(UserSearching(users: allUsers));

    final result = await searchUsers(SearchUsersParams(query: event.query));

    result.fold(
      (failure) {
        if (failure is NoDataFailure) {
          emit(UserSearchEmpty(query: event.query));
        } else {
          emit(UserError(_mapFailureToMessage(failure)));
        }
      },
      (filteredUsers) {
        if (filteredUsers.isEmpty) {
          emit(UserSearchEmpty(query: event.query));
        } else {
          emit(UserSearchSuccess(
            users: filteredUsers,
            query: event.query,
          ));
        }
      },
    );
  }

  Future<void> _onRefreshUsers(
    RefreshUsers event,
    Emitter<UserState> emit,
  ) async {
    add(const FetchUsers(isRefresh: true));
  }

  void _onClearSearch(
    ClearSearch event,
    Emitter<UserState> emit,
  ) {
    currentSearchQuery = '';
    emit(UserLoaded(
      users: allUsers,
      hasReachedMax: false,
      searchQuery: '',
    ));
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return 'Server error. Please try again.';
      case NetworkFailure:
        return 'No internet connection. Showing cached data.';
      case TimeoutFailure:
        return 'Request timeout. Please try again.';
      case NoDataFailure:
        return 'No users found.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
