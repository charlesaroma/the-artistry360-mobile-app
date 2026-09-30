// ─── Community Card ───────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';

/// The WhatsApp community card from the Studio's settings: join the group,
/// follow the channel. Hidden when it's off or has no safe link.
class CommunityCard extends StatelessWidget {
  const CommunityCard(this.community, {super.key});
  final Community community;

  @override
  Widget build(BuildContext context) {
    if (!community.isShown) return const SizedBox.shrink();
    final group = community.groupUrl, channel = community.channelUrl;
    return Semantics(
      container: true,
      child: GlassPanel(
        radius: AppRadii.stage,
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.whatsapp.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: const Icon(Icons.forum_rounded, color: AppColors.whatsapp, size: 22),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(child: Semantics(header: true, child: Text(community.heading, style: AppText.subheading))),
          ]),
          if (community.body.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Text(community.body, style: AppText.small),
          ],
          const SizedBox(height: AppSpace.lg),
          Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: [
            if (group != null) AppButton(label: 'Join the group', icon: Icons.group_add_rounded, onPressed: () => WebLinks.openApp(Uri.parse(group))),
            if (channel != null) AppButton.glass(label: 'Follow the channel', icon: Icons.campaign_rounded, onPressed: () => WebLinks.openApp(Uri.parse(channel))),
          ]),
        ]),
      ),
    );
  }
}
