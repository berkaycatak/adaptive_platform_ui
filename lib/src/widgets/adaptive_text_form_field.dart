import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../platform/platform_info.dart';

/// An adaptive text form field that renders platform-specific styles
///
/// On iOS: Uses a CupertinoTextField integrated with the surrounding Form.
/// On Android: Uses Material TextFormField
class AdaptiveTextFormField extends StatelessWidget {
  /// Creates an adaptive text form field
  const AdaptiveTextFormField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.initialValue,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.obscureText = false,
    this.autocorrect = true,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onSaved,
    this.validator,
    this.inputFormatters,
    this.padding,
    this.decoration,
    this.cupertinoDecoration,
    this.autovalidateMode,
    this.onTapOutside,
    this.autofillHints,
  });

  /// Controls the text being edited. Its text supplies the initial form value.
  final TextEditingController? controller;

  /// Defines the keyboard focus for this widget.
  final FocusNode? focusNode;

  /// A lighter colored placeholder hint that appears on the first line when
  /// the text entry field is empty.
  final String? placeholder;

  /// The initial text when no [controller] is supplied.
  final String? initialValue;

  /// The type of keyboard to use for editing the text.
  final TextInputType? keyboardType;

  /// The type of action button to use for the keyboard.
  final TextInputAction? textInputAction;

  /// Configures how the platform keyboard will select an uppercase or
  /// lowercase keyboard.
  final TextCapitalization textCapitalization;

  /// The style to use for the text being edited.
  final TextStyle? style;

  /// How the text should be aligned horizontally.
  final TextAlign textAlign;

  /// The maximum number of lines to show at one time.
  final int? maxLines;

  /// The minimum number of lines to occupy when the content spans fewer lines.
  final int? minLines;

  /// The maximum number of characters to allow in the text field.
  final int? maxLength;

  /// Whether to hide the text being edited.
  final bool obscureText;

  /// Whether to enable autocorrection.
  final bool autocorrect;

  /// Whether this text field should focus itself if nothing else is already focused.
  final bool autofocus;

  /// Whether the text field is enabled.
  final bool enabled;

  /// Whether the text field is read-only.
  final bool readOnly;

  /// A widget that appears before the editable part of the text field.
  final Widget? prefix;

  /// A widget that appears after the editable part of the text field.
  final Widget? suffix;

  /// An icon that appears before the editable part of the text field.
  final Widget? prefixIcon;

  /// An icon that appears after the editable part of the text field.
  final Widget? suffixIcon;

  /// Called when the user initiates a change to the TextField's value.
  final ValueChanged<String>? onChanged;

  /// Called when the user indicates that they are done editing the text.
  final ValueChanged<String>? onSubmitted;

  /// Called when the text field is tapped.
  final VoidCallback? onTap;

  /// Called when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// An optional method to validate the input.
  final FormFieldValidator<String>? validator;

  /// Optional input validation and formatting overrides.
  final List<TextInputFormatter>? inputFormatters;

  /// Padding around the text entry area.
  final EdgeInsetsGeometry? padding;

  /// The decoration to show around the text field (Material only).
  final InputDecoration? decoration;

  /// The box decoration for the iOS text field.
  ///
  /// Use this to override the default iOS styling, for example to make the
  /// field transparent when used inside a [CupertinoFormRow] or
  /// an inset grouped form section.
  ///
  /// When null, defaults to a rounded rect with
  /// [CupertinoColors.tertiarySystemBackground].
  final BoxDecoration? cupertinoDecoration;

  /// Used to enable/disable this form field auto validation and update its error text.
  final AutovalidateMode? autovalidateMode;

  /// Called when a tap is detected outside the text field.
  final TapRegionCallback? onTapOutside;

  /// Optional autofill hints for the text field.
  final List<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return _CupertinoTextFormField(this);
    }

    return _buildMaterialTextFormField(context);
  }

  Widget _buildCupertinoTextFormField(String resetText) {
    return _CupertinoFormField(
      controller: controller,
      initialValue: resetText,
      onChanged: onChanged,
      enabled: enabled,
      validator: validator,
      onSaved: onSaved,
      autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CupertinoTextField(
              controller: (field as _CupertinoFormFieldState).controller,
              focusNode: focusNode,
              placeholder: placeholder,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textCapitalization: textCapitalization,
              style: style,
              textAlign: textAlign,
              maxLines: maxLines,
              minLines: minLines,
              maxLength: maxLength,
              obscureText: obscureText,
              autocorrect: autocorrect,
              autofocus: autofocus,
              enabled: enabled,
              readOnly: readOnly,
              onTapOutside: onTapOutside,
              autofillHints: autofillHints,
              prefix:
                  prefix ??
                  (prefixIcon != null
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6, right: 6),
                          child: GestureDetector(
                            onTap: () {
                              // Prevent focus when tapping on prefix icon
                            },
                            child: prefixIcon,
                          ),
                        )
                      : null),
              suffix:
                  suffix ??
                  (suffixIcon != null
                      ? Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () {
                              // Prevent focus when tapping on suffix icon
                            },
                            child: suffixIcon,
                          ),
                        )
                      : null),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onTap: onTap,
              inputFormatters: inputFormatters,
              padding:
                  padding ??
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration:
                  cupertinoDecoration ??
                  BoxDecoration(
                    color: enabled
                        ? CupertinoColors.tertiarySystemBackground
                        : CupertinoColors.quaternarySystemFill,
                    border: field.hasError
                        ? Border.all(color: CupertinoColors.systemRed, width: 1)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
            ),
            if (field.hasError && field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(
                    color: CupertinoColors.systemRed,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMaterialTextFormField(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      initialValue: initialValue,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      obscureText: obscureText,
      autocorrect: autocorrect,
      autofocus: autofocus,
      enabled: enabled,
      readOnly: readOnly,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      onSaved: onSaved,
      validator: validator,
      inputFormatters: inputFormatters,
      autovalidateMode: autovalidateMode,
      onTapOutside: onTapOutside,
      autofillHints: autofillHints,
      decoration:
          decoration ??
          InputDecoration(
            hintText: placeholder,
            prefixIcon: prefixIcon,
            // Use suffixIcon instead of suffix to prevent extra vertical space
            // Priority: suffixIcon parameter, then suffix parameter (mapped to suffixIcon)
            suffixIcon: suffixIcon ?? suffix,
            prefix: prefix,
            // Don't use suffix in InputDecoration - causes spacing issues
            isDense: true, // Critical for reducing extra space
            suffixIconConstraints: (suffixIcon ?? suffix) != null
                ? const BoxConstraints(minWidth: 48, minHeight: 48)
                : null,
            prefixIconConstraints: prefixIcon != null
                ? const BoxConstraints(minWidth: 48, minHeight: 48)
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding:
                padding ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
    );
  }
}

// Capture the controller's starting text once. Rebuilding a parent after an
// edit must not change the value FormField.reset() restores.
class _CupertinoTextFormField extends StatefulWidget {
  const _CupertinoTextFormField(this.field);

  final AdaptiveTextFormField field;

  @override
  State<_CupertinoTextFormField> createState() =>
      _CupertinoTextFormFieldState();
}

class _CupertinoTextFormFieldState extends State<_CupertinoTextFormField> {
  late String? _initialText = widget.field.controller?.text;

  @override
  void didUpdateWidget(_CupertinoTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.field.controller != oldWidget.field.controller) {
      _initialText = widget.field.controller?.text;
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.field._buildCupertinoTextFormField(
        _initialText ?? widget.field.initialValue ?? '',
      );
}

class _CupertinoFormField extends FormField<String> {
  const _CupertinoFormField({
    required this.controller,
    required super.initialValue,
    required this.onChanged,
    required super.enabled,
    required super.validator,
    required super.onSaved,
    required super.autovalidateMode,
    required super.builder,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _CupertinoFormFieldState();
}

class _CupertinoFormFieldState extends FormFieldState<String> {
  late TextEditingController controller;

  @override
  _CupertinoFormField get widget => super.widget as _CupertinoFormField;

  @override
  void initState() {
    super.initState();
    controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
    controller.addListener(_syncText);
  }

  @override
  void didUpdateWidget(_CupertinoFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;

    final previous = controller;
    previous.removeListener(_syncText);
    controller =
        widget.controller ?? TextEditingController.fromValue(previous.value);
    if (oldWidget.controller == null) previous.dispose();
    setValue(controller.text);
    controller.addListener(_syncText);
  }

  void _syncText() {
    // Selection and composing changes should not trigger form validation.
    if (controller.text != value) didChange(controller.text);
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (controller.text != value) controller.text = value ?? '';
  }

  @override
  void reset() {
    final text = widget.initialValue!;
    // Ignore the controller notification while resetting interaction and errors.
    setValue(text);
    controller.value = TextEditingValue(text: text);
    super.reset();
    widget.onChanged?.call(text);
  }

  @override
  void dispose() {
    controller.removeListener(_syncText);
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }
}
