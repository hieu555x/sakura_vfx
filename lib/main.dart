import 'package:flutter/material.dart';

import 'fx/squashy.dart';
import 'gallery_page.dart';
import 'theme.dart';

void main() {
  runApp(const SakugaVfxApp());
}

class SakugaVfxApp extends StatelessWidget {
  const SakugaVfxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SakugaFXHost(
      child: Scaffold(backgroundColor: Sk.page, body: const GalleryPage()),
    );
  }
}
