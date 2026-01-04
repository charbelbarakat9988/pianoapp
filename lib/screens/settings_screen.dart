import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundOn = true;
  bool highlightOn = true;

  Widget settingTile({
    required String title,
    required String subtitle,
    required Widget trailing,
    IconData? icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppTheme.card2,
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        children: [
          if (icon != null)
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppTheme.line.withAlpha(153),
              ),
              child: Icon(icon, color: AppTheme.text),
            ),
          if (icon != null) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                      color: AppTheme.subtext,
                      height: 1.2,
                      fontSize: 13,
                    )),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Customize",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),

            settingTile(
              title: "Sound",
              subtitle: "Play sound when pressing keys",
              icon: Icons.volume_up,
              trailing: Switch(
                value: soundOn,
                onChanged: (v) => setState(() => soundOn = v),
              ),
            ),

            settingTile(
              title: "Key Highlight",
              subtitle: "Show glowing keys during prompt playback",
              icon: Icons.auto_awesome,
              trailing: Switch(
                value: highlightOn,
                onChanged: (v) => setState(() => highlightOn = v),
              ),
            ),

            settingTile(
              title: "Reset Progress",
              subtitle: "Delete all attempts & stats (backend not connected yet)",
              icon: Icons.delete_forever,
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: AppTheme.bad),
                onPressed: () => showMsg("Reset not connected yet ✅"),
              ),
            ),

            // Debug: view/clear stored token
            settingTile(
              title: "Debug: Token",
              subtitle: "View or clear stored auth token (debug)",
              icon: Icons.vpn_key,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility, color: AppTheme.accent2),
                    onPressed: () async {
                      final token = await AuthStore().getToken();
                      if (!mounted) return;
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Stored token'),
                          content: SelectableText(token ?? '<none>'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppTheme.bad),
                    onPressed: () async {
                      await AuthStore().clear();
                      if (!mounted) return;
                      showMsg('Token cleared');
                    },
                  ),
                ],
              ),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.line),
                color: AppTheme.card,
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.accent2),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Version 1.0 — Ear training app for CSCI410 Project 2",
                      style: TextStyle(color: AppTheme.subtext),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
