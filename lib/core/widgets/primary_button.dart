import 'package:material_ui/material_ui.dart';

/// The main action at the bottom of a screen ("Continue", "Finish").
///
/// Pass `onPressed: null` to show it disabled.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }
}
