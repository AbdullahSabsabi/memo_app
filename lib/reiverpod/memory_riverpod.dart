import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:memo/models/memory_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

class MemoryListNotifier extends StateNotifier<List<Memory>> {
  MemoryListNotifier() : super([]);
  String? _currentUserEmail;

  String get _memoryKey => 'memories_list_${_currentUserEmail ?? "guest"}';

  final _loadingCompleter = Completer<void>();
  Future<void> get loadingFuture => _loadingCompleter.future;

  Future<void> _loadCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUserEmail = prefs.getString('current_user_email');
  }

  Future<void> _saveMemories() async {
    if (_currentUserEmail == null) {
      await _loadCurrentUserEmail();
    }

    final prefs = await SharedPreferences.getInstance();
    final jsonStringList = state
        .map((memory) => json.encode(memory.toJson()))
        .toList();
    await prefs.setStringList(_memoryKey, jsonStringList);
  }

  Future<void> loadMemories() async {
    try {
      await _loadCurrentUserEmail();

      final prefs = await SharedPreferences.getInstance();
      final jsonStringList = prefs.getStringList(_memoryKey);

      if (jsonStringList != null) {
        final List<Memory> loadedMemories = jsonStringList.map((jsonString) {
          final jsonMap = json.decode(jsonString);
          return Memory.fromJson(jsonMap);
        }).toList();

        loadedMemories.sort((a, b) => b.date.compareTo(a.date));
        state = loadedMemories;
      } else {
        state = [];
      }
    } catch (e) {
      debugPrint('Error loading memories: $e');
    } finally {
      if (!_loadingCompleter.isCompleted) {
        _loadingCompleter.complete();
      }
    }
  }

  void addMemory({
    required String title,
    required String content,
    required DateTime date,
  }) {
    final newMemory = Memory(
      id: _uuid.v4(),
      title: title,
      content: content,
      date: date,
    );

    final newList = [newMemory, ...state];
    newList.sort((a, b) => b.date.compareTo(a.date));
    state = newList;

    _saveMemories();
  }

  void updateMemory(Memory updatedMemory) {
    state = [
      for (final memory in state)
        if (memory.id == updatedMemory.id) updatedMemory else memory,
    ];

    state.sort((a, b) => b.date.compareTo(a.date));
    _saveMemories();
  }

  void deleteMemory(String id) {
    state = state.where((memory) => memory.id != id).toList();
    _saveMemories();
  }
}

final memoryListProvider =
    StateNotifierProvider<MemoryListNotifier, List<Memory>>((ref) {
      return MemoryListNotifier();
    });

final sortedMemoriesProvider = Provider<List<Memory>>((ref) {
  return ref.watch(memoryListProvider);
});

final initialLoadProvider = FutureProvider<void>((ref) {
  return ref.read(memoryListProvider.notifier).loadingFuture;
});
