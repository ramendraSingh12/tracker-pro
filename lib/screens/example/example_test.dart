import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/services/firebase_services.dart';

class ExampleTest extends ConsumerWidget {
  const ExampleTest({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).currentUser;
    return Scaffold(
      body: StreamBuilder(
        stream: FirebaseServices(uid: user!.uid).historyStream,
        builder: (context, snapshot) {
          final data = snapshot.data;

          if (snapshot.hasData &&
              snapshot.connectionState == ConnectionState.active) {
            return ListView.builder(
              itemCount: data?.length,
              itemBuilder: (context, index) {
                final item = data![index];
                return ListTile(
                  trailing: Text(item.date),
                  title: Text(item.score.toString()),
                );
              },
            );
          }
          return Container();
        },
      ),
    );
  }
}
