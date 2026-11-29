import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/household.dart';

class HouseholdListPage extends StatelessWidget {
  const HouseholdListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Household>('households');

    return Scaffold(
      appBar: AppBar(title: const Text('Households')),
      body: ValueListenableBuilder<Box<Household>>(
        valueListenable: box.listenable(),
        builder: (context, box, _) {
          final items = box.values.toList();
          if (items.isEmpty) {
            return const Center(child: Text('No households yet'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final h = items[i];
              return ListTile(
                leading: CircleAvatar(child: Text(h.headName[0])),
                title: Text(h.headName),
                subtitle: Text('${h.village} • ${h.memberCount} members'),
              );
            },
          );
        },
      ),
    );
  }
}