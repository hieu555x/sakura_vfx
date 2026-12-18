import 'package:flutter/material.dart';
import 'package:sakuga_vfx/sakuga_vfx.dart';

import 'gallery_page.dart';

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
