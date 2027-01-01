import 'package:flutter/material.dart';

import '../services/premium_service.dart';
import '../services/progress_service.dart';
import 'premium_upsell.dart';

/// Bookmark toggle for a word (Saved Words, free feature).
class SaveWordButton extends StatefulWidget {
  const SaveWordButton({super.key, required this.wordId});
  final String wordId;

  @override
  State<SaveWordButton> createState() => _SaveWordButtonState();
}

class _SaveWordButtonState extends State<SaveWordButton> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    ProgressService.instance.isSaved(widget.wordId).then((v) {
      if (mounted) setState(() => _saved = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _saved ? 'Remove from Saved Words' : 'Save this word',
      icon: Icon(
        _saved ? Icons.bookmark : Icons.bookmark_border,
        color: _saved ? Colors.deepOrange : null,
      ),
      onPressed: () async {
        if (!_saved && !PremiumService.instance.isPremium) {
          final saved = await ProgressService.instance.savedIds;
          if (saved.length >= PremiumService.freeSavedWordsLimit) {
            if (!context.mounted) return;
            await showSavedLimitDialog(context);
            return;
          }
        }
        final now =
            await ProgressService.instance.toggleSaved(widget.wordId);
        if (!mounted) return;
        setState(() => _saved = now);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(now ? 'Word saved 🔖' : 'Removed from Saved Words'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }
}
