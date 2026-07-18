import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'failures.dart';

// Maps Supabase / low-level exceptions to typed [Failure]s. These are returned
// (not thrown) so that each `on ...` clause in a repository can convert its own
// exception type without being short-circuited by a sibling handler.

Failure failureFromAuthException(AuthException e) {
  final code = int.tryParse(e.statusCode ?? '');
  switch (code) {
    case 400:
      return const ServerFailure('Invalid email or password. Please check your credentials.');
    case 401:
      return const ServerFailure('Your session has expired. Please log in again.');
    case 403:
      return const ServerFailure('Access denied. You do not have permission to perform this action.');
    case 404:
      return const ServerFailure('Account not found. Please check your email or sign up.');
    case 422:
      return const ServerFailure('Invalid input. Please check your details and try again.');
    case 429:
      return const ServerFailure('Too many attempts. Please wait a moment and try again.');
    case 500:
      return const ServerFailure('A server error occurred. Please try again later.');
    default:
      return ServerFailure(e.message);
  }
}

Failure failureFromPostgrestException(PostgrestException e) {
  switch (e.code) {
    case '23505':
      return const ServerFailure('This account already exists. Please use a different email or phone.');
    case '23503':
      return const ServerFailure('Related data not found. Please try again.');
    case '23502':
      return const ServerFailure('Missing required information. Please fill in all fields.');
    case '22P02':
      return const ServerFailure('Invalid data format. Please check your input.');
    case '42501':
      return const ServerFailure('You do not have permission to perform this action.');
    case 'PGRST116':
      return const ServerFailure('Record not found.');
    case 'PGRST301':
      return const ServerFailure('Your session has expired. Please log in again.');
    case 'PGRST302':
      return const ServerFailure('Invalid session. Please log in again.');
    default:
      return ServerFailure(e.message);
  }
}

Failure failureFromSocketException(SocketException e) {
  switch (e.osError?.errorCode) {
    case 7:
    case 8:
    case 111:
      return const NetworkFailure('Cannot reach the server. Check your internet connection.');
    case 101:
      return const NetworkFailure('No internet connection. Please check your network settings.');
    case 110:
      return const NetworkFailure('Connection timed out. Please try again.');
    default:
      return const NetworkFailure('A network error occurred. Please check your connection.');
  }
}
