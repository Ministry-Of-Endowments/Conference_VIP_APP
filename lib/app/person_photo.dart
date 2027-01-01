import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/session.dart';
import 'theme.dart';

/// Someone's photo in a gold circle, or the first letter of their name while
/// it loads or when there is none. The photo is a server path that needs the
/// guest's token, so it is fetched through [ApiClient.getBytes], not as a
/// plain image link. It loads again when the profile is reloaded.
class PersonPhoto extends StatefulWidget {
  const PersonPhoto({
    super.key,
    required this.url,
    required this.name,
    this.size = 56,
  });

  final String? url;
  final String name;
  final double size;

  @override
  State<PersonPhoto> createState() => _PersonPhotoState();
}

class _PersonPhotoState extends State<PersonPhoto> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    Session.reloads.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    Session.reloads.removeListener(_load);
    super.dispose();
  }

  @override
  void didUpdateWidget(PersonPhoto old) {
    super.didUpdateWidget(old);
    if (old.url == widget.url) return;
    _bytes = null;
    _load();
  }

  Future<void> _load() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    try {
      final bytes = await ApiClient.getBytes(url);
      if (mounted && url == widget.url && bytes.isNotEmpty) {
        setState(() => _bytes = bytes);
      }
    } catch (_) {
      // No photo or offline: keep the initial.
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name;
    final size = widget.size;
    final bytes = _bytes;
    final initial = Text(
      name.isEmpty ? '' : name.characters.first,
      style: body(
        size: size * 22 / 56,
        weight: FontWeight.w800,
        color: VipColors.goldText,
      ),
    );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.goldFill(0.12),
        shape: BoxShape.circle,
        border: Border.all(color: VipColors.goldA(0.35)),
      ),
      child: bytes == null
          ? initial
          : Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => initial,
            ),
    );
  }
}
