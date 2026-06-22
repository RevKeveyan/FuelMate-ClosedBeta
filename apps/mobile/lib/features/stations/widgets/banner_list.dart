import 'package:flutter/material.dart';

class BannerList extends StatelessWidget {
  const BannerList({super.key, required this.banners});

  final List<Map<String, dynamic>> banners;

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: banners.map((b) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: Text(b['title']?.toString() ?? ''),
            subtitle: Text(b['message']?.toString() ?? ''),
          ),
        );
      }).toList(),
    );
  }
}
