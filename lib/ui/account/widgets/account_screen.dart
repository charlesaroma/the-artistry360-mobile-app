import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// Phase A1 account: who's signed in, links out to the websites (SRS E-06),
/// the legal pages, and sign out. Membership, Security, Playback, Viewing
/// activity and Privacy & data (as on the web) come in phase A2.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(sessionProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        children: [
          if (member != null)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.brand,
                foregroundColor: Colors.black,
                child: Text(member.name.isEmpty ? '?' : member.name[0].toUpperCase()),
              ),
              title: Text(member.name),
              subtitle: Text(member.email, style: const TextStyle(color: AppColors.textMuted)),
            ),
          const Divider(),
          _link('Voting', Icons.how_to_vote_outlined, WebLinks.voting()),
          _link('Academy & classes', Icons.school_outlined, WebLinks.academy()),
          const Divider(),
          _link('Terms of Use', Icons.description_outlined, WebLinks.legal('terms')),
          _link('Privacy Policy', Icons.privacy_tip_outlined, WebLinks.legal('privacy')),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
            title: const Text('Sign out', style: TextStyle(color: AppColors.danger)),
            onTap: () => ref.read(sessionProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }

  Widget _link(String label, IconData icon, Uri uri) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.textMuted),
        onTap: () => WebLinks.open(uri),
      );
}
