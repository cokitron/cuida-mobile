import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';

/// Temporary route target until its real view lands.
///
/// ponytail: sign-in is Phase 2 view 2 (form + labels + submit); home is the
/// post-auth destination (scenario 3). Replaced in their own cycles, not now.
class StubPage extends StatelessWidget {
  const StubPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: Center(child: Text(title, style: AppTextStyles.displayMd)),
    );
  }
}
