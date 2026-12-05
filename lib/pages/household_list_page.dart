import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/household_repository.dart';
import 'household_form_page.dart';
import '../widgets/sync_status_bar.dart';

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
            body: Column(
        children: [
          const SyncStatusBar(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No households yet'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final h = items[i];
                      final visits = repo.visitsFor(h.id);
                      final unsynced = visits.where((v) => !v.synced).length;
                      return ListTile(
                        tileColor:
                            unsynced > 0 ? Colors.orange.shade50 : null,
                        leading: CircleAvatar(child: Text(h.headName[0])),
                        title: Text(h.headName),
                        subtitle: Text(
                            '${h.village} • ${h.memberCount} members • ${visits.length} visits'
                            '${unsynced > 0 ? ' • $unsynced unsynced' : ''}'),
                        trailing: Icon(
                          unsynced > 0 ? Icons.sync_problem : Icons.check_circle,
                          color: unsynced > 0 ? Colors.orange : Colors.green,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HouseholdFormPage(household: h),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}