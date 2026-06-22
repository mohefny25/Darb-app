import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'failures.dart';

class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error occurred.']);

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection.']);

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error occurred.']);

  @override
  String toString() => message;
}

// Handles Supabase auth errors (login, register, OTP, password reset …)
Never handleAuthException(AuthException e) {
  final code = int.tryParse(e.statusCode ?? '');
  switch (code) {
    case 400:
      throw ServerException('Invalid email or password. Please check your credentials.');
    case 401:
      throw ServerException('Your session has expired. Please log in again.');
    case 403:
      throw ServerException('Access denied. You do not have permission to perform this action.');
    case 404:
      throw ServerException('Account not found. Please check your email or sign up.');
    case 422:
      throw ServerException('Invalid input. Please check your details and try again.');
    case 429:
      throw ServerException('Too many attempts. Please wait a moment and try again.');
    case 500:
      throw ServerException('A server error occurred. Please try again later.');
    default:
      throw ServerException(e.message);
  }
}

// Handles Supabase database errors (PostgREST / PostgreSQL)
Never handlePostgrestException(PostgrestException e) {
  switch (e.code) {
    case '23505': // unique_violation — duplicate key
      throw ServerException('This account already exists. Please use a different email or phone.');
    case '23503': // foreign_key_violation — referenced row missing
      throw ServerException('Related data not found. Please try again.');
    case '23502': // not_null_violation — required column is null
      throw ServerException('Missing required information. Please fill in all fields.');
    case '22P02': // invalid_text_representation — wrong data format
      throw ServerException('Invalid data format. Please check your input.');
    case '42501': // insufficient_privilege
      throw ServerException('You do not have permission to perform this action.');
    case 'PGRST116': // .single() returned no rows
      throw ServerException('Record not found.');
    case 'PGRST301': // JWT expired
      throw ServerException('Your session has expired. Please log in again.');
    case 'PGRST302': // JWT invalid
      throw ServerException('Invalid session. Please log in again.');
    default:
      throw ServerException(e.message);
  }
}

// Handles low-level network errors (no connectivity, timeout …)
Never handleNetworkException(SocketException e) {
  switch (e.osError?.errorCode) {
    case 7:  // ENOENT — host not found
    case 8:  // ENOEXEC
    case 111: // ECONNREFUSED
      throw NetworkException('Cannot reach the server. Check your internet connection.');
    case 101: // ENETUNREACH — network unreachable
      throw NetworkException('No internet connection. Please check your network settings.');
    case 110: // ETIMEDOUT
      throw NetworkException('Connection timed out. Please try again.');
    default:
      throw NetworkException('A network error occurred. Please check your connection.');
  }
}

// ── Return-based helpers (use these in catch blocks instead of the Never
//    functions above, which cannot be caught by sibling handlers) ──────────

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
