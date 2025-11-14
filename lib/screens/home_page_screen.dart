import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memo/constant.dart';
import 'package:memo/reiverpod/memory_riverpod.dart';
import 'package:memo/screens/create_memory_screen.dart';
import 'package:memo/screens/detailes_memory_screen.dart';
import 'package:memo/widgets/logo_appbar_widget.dart';

class HomepageScreen extends ConsumerWidget {
  HomepageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(memoryListProvider.notifier);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.loadMemories();
    });

    final initialLoadAsyncValue = ref.watch(initialLoadProvider);

    if (initialLoadAsyncValue.isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.brown)),
      );
    }
    final memories = ref.watch(sortedMemoriesProvider);

    if (memories.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: LogoAppbarWidget(),
          backgroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 100),
              Image(image: AssetImage('assets/images/ph_empty.png')),
              const SizedBox(height: 15),
              const Text(
                'Create your first Memories',
                style: TextStyle(fontSize: 20, color: Colors.black),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 40,
                width: 200,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateMemoryScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Colors.black, width: 1),
                    ),
                  ),
                  child: const Text(
                    'Create',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: LogoAppbarWidget(),
        backgroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: memories.length,
        itemBuilder: (context, index) {
          final memory = memories[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MemorySinglePage(memory: memory, index: index),
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24, vertical: 5),
              padding: EdgeInsets.all(15),
              width: double.infinity,
              decoration: BoxDecoration(
                color: KprimaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${memory.date.toString().substring(0, 10)}'),
                  Text(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    '${memory.title} #${index + 1}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    '${memory.content.substring(0, min(30, memory.content.length))}  #${index + 1}',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
