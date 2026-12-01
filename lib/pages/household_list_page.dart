import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/household_repository.dart';
import 'household_form_page.dart';

class HouseholdListPage extends StatelessWidget {
  const HouseholdListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<HouseholdRepository>();
    final items = repo.households;

    return Scaffold(
      appBar: AppBar(title: const Text('Households')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HouseholdFormPage()),
        ),
        child: const Icon(Icons.add),
      ),
      body: items.isEmpty
          ? const Center(child: Text('No households yet'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final h = items[i];
                final visitCount = repo.visitsFor(h.id).length;
                return ListTile(
                  leading: CircleAvatar(child: Text(h.headName[0])),
                  title: Text(h.headName),
                  subtitle: Text(
                      '${h.village} • ${h.memberCount} members • $visitCount visits'),
                  trailing: const Icon(Icons.edit),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HouseholdFormPage(household: h),
                    ),
                  ),
                );
              },
            ),
    );
  }
}