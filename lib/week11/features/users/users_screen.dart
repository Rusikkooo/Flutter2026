import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            key: const Key('add-user'),
            tooltip: 'New user',
            icon: const Icon(Icons.person_add_alt_1),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
              );
            },
          ),
        ],
      ),
      body: model.loading
          ? const LoadingView()
          : switch (model.error) {
              null => UserList(users: model.items, onRefresh: model.load),
              NoConnectionException() => Offline(onRetry: model.load),
              NotFoundException() ||
              UnauthorizedException() => RequestError(onRetry: model.load),
              ServerException(:final status) => ServerError(
                status: status,
                onRetry: model.load,
              ),
              BadResponseException() => const GenericError(),
            },
    );
  }
}

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save(UsersModel model) async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final draft = User(
      id: 0,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      address: const Address(
        street: '',
        suite: '',
        city: '',
        zipcode: '',
        geo: Geo(lat: 0, lng: 0),
      ),
      phone: '',
      website: null,
      company: (name: '', catchPhrase: '', bs: ''),
    );

    try {
      final created = await model.createUser(draft);
      if (created != null && mounted) {
        Navigator.of(context).pop();
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final message = switch (error) {
        NoConnectionException() => 'No internet connection',
        ServerException(:final status) => 'Server error ($status)',
        NotFoundException() ||
        UnauthorizedException() => 'The user could not be created',
        BadResponseException() => 'The server returned an invalid response',
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final requiredError = _required(value, 'Email');
    if (requiredError != null) {
      return requiredError;
    }
    final email = value?.trim() ?? '';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('New user')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('new-user-name'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              textInputAction: TextInputAction.next,
              validator: (value) => _required(value, 'Name'),
            ),
            TextFormField(
              key: const Key('new-user-username'),
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
              textInputAction: TextInputAction.next,
              validator: (value) => _required(value, 'Username'),
            ),
            TextFormField(
              key: const Key('new-user-email'),
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: _validateEmail,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('save-user'),
              onPressed: model.saving ? null : () => unawaited(_save(model)),
              icon: model.saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(model.saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class Offline extends StatelessWidget {
  const Offline({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ErrorMessage(message: 'No internet connection', onRetry: onRetry);
  }
}

class RequestError extends StatelessWidget {
  const RequestError({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ErrorMessage(
      message: 'The requested users could not be loaded',
      onRetry: onRetry,
    );
  }
}

class ServerError extends StatelessWidget {
  const ServerError({required this.status, required this.onRetry, super.key});

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ErrorMessage(message: 'Server error ($status)', onRetry: onRetry);
  }
}

class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('The server returned a response the app could not read.'),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class UserList extends StatelessWidget {
  const UserList({required this.users, required this.onRefresh, super.key});

  final List<User> users;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            title: Text(user.name),
            subtitle: Text('${user.email}\n${user.address.city}'),
            isThreeLine: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UserDetailScreen(user: user),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailRow(label: 'ID', value: '${user.id}'),
          _DetailRow(label: 'Name', value: user.name),
          _DetailRow(label: 'Username', value: user.username),
          _DetailRow(label: 'Email', value: user.email),
          _DetailRow(label: 'Phone', value: user.phone, onTap: () {}),
          _DetailRow(
            label: 'Website',
            value: user.website ?? 'Not provided',
            onTap: () {},
          ),
          _DetailRow(label: 'Street', value: user.address.street),
          _DetailRow(label: 'Suite', value: user.address.suite),
          _DetailRow(label: 'City', value: user.address.city),
          _DetailRow(label: 'Zip code', value: user.address.zipcode),
          _DetailRow(
            label: 'Coordinates',
            value: '${user.address.geo.lat}, ${user.address.geo.lng}',
          ),
          _DetailRow(label: 'Company', value: user.company.name),
          _DetailRow(label: 'Catch phrase', value: user.company.catchPhrase),
          _DetailRow(label: 'Business', value: user.company.bs),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(value),
      onTap: onTap,
    );
  }
}
