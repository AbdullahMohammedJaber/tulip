import 'package:flutter/material.dart';

/// Wraps a field and shows its validation error inline, directly below it.
class ValidateWidget extends FormField {
  ValidateWidget({super.onSaved, super.validator, Widget? child, super.key})
    : super(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        builder: (FormFieldState state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child!,
              if (state.hasError)
                Builder(
                  builder: (BuildContext context) {
                    final color = Theme.of(context).colorScheme.error;
                    return Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 6,
                          start: 2,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.error_outline_rounded,
                                size: 16,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                state.errorText!,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 13,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      );
}
