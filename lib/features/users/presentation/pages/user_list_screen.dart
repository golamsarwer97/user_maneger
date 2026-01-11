import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../domain/entities/user_entity.dart';
import '../bloc/user_bloc.dart';
import '../widgets/search_bar.dart';
import '../widgets/user_list_item.dart';
import './user_details_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<UserBloc>().add(const FetchUsers());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      context.read<UserBloc>().add(const FetchUsers());
    }
  }

  void _onSearchChanged(String query) {
    context.read<UserBloc>().add(SearchUser(query));
  }

  void _onRefresh() {
    context.read<UserBloc>().add(const RefreshUsers());
  }

  void _onRetry() {
    context.read<UserBloc>().add(const FetchUsers(isRefresh: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('About'),
                  content: const Text(
                    'User Manager App\n\n'
                    'Features:\n'
                    '• Fetch users from API\n'
                    '• Search functionality\n'
                    '• Infinite scrolling\n'
                    '• Caching\n'
                    '• Error handling\n'
                    '• Offline support',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchBarWidget(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onClear: () {
                _searchController.clear();
                context.read<UserBloc>().add(const ClearSearch());
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                return _buildBody(state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(UserState state) {
    if (state is UserInitial || state is UserLoading) {
      return const LoadingWidget();
    } else if (state is UserError) {
      return ErrorWidgetComponent(
        message: state.message,
        onRetry: _onRetry,
      );
    } else if (state is UserEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No users found',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (state is UserLoaded || state is UserLoadingMore || state is UserSearching || state is UserSearchSuccess || state is UserSearchEmpty) {
      final users = _getUsersFromState(state);
      final isLoadingMore = state is UserLoadingMore;
      final isSearching = state is UserSearching;
      final isSearchEmpty = state is UserSearchEmpty;
      final searchQuery = _getSearchQueryFromState(state);

      if (isSearchEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(height: 16),
              Text(
                'No users found for "$searchQuery"',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async => _onRefresh(),
        child: ListView.builder(
          controller: _scrollController,
          itemCount: users.length + (isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= users.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final user = users[index];
            return UserListItem(
              user: user,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserDetailScreen(user: user),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    return Container();
  }

  List<User> _getUsersFromState(UserState state) {
    if (state is UserLoaded) return state.users;
    if (state is UserLoadingMore) return state.users;
    if (state is UserSearching) return state.users;
    if (state is UserSearchSuccess) return state.users;
    return [];
  }

  String _getSearchQueryFromState(UserState state) {
    if (state is UserSearchEmpty) return state.query;
    if (state is UserSearchSuccess) return state.query;
    if (state is UserLoaded) return state.searchQuery;
    return '';
  }
}
