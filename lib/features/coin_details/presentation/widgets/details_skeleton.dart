import 'package:flutter/material.dart';

import '../../../../core/widgets/state_widgets.dart';

class DetailsSkeleton extends StatelessWidget {
  const DetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerScope(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ShimmerBox(height: 52, circle: true),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 130, height: 16),
                    SizedBox(height: 8),
                    ShimmerBox(width: 80, height: 12),
                  ],
                ),
              ],
            ),
            SizedBox(height: 22),
            ShimmerBox(width: 200, height: 38, radius: 10),
            SizedBox(height: 12),
            ShimmerBox(width: 90, height: 26, radius: 10),
            SizedBox(height: 22),
            ShimmerBox(height: 330, radius: 24),
          ],
        ),
      ),
    );
  }
}