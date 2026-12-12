import 'package:callerapp_frontend/presentation/widgets/app_bottom_sheet.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AgendaProspectOption<T> {
  final T value;
  final String label;

  const AgendaProspectOption({required this.value, required this.label});
}

class AgendaProspectSelector<T> extends StatelessWidget {
  final T value;
  final List<AgendaProspectOption<T>> options;
  final ValueChanged<T> onChanged;
  final FormFieldValidator<T>? validator;
  final String searchHint;
  final bool enabled;

  const AgendaProspectSelector({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.validator,
    this.searchHint = 'Buscar prospecto',
    this.enabled = true,
  });

  String _labelFor(T selected) =>
      options.firstWhere((option) => option.value == selected).label;

  Future<T?> _showOptions(BuildContext context) => showAppBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _ProspectOptionsSheet<T>(
      options: options,
      selected: value,
      searchHint: searchHint,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return FormField<T>(
      initialValue: value,
      validator: validator,
      builder: (field) => InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radius6),
        onTap: !enabled
            ? null
            : () async {
                final selected = await _showOptions(context);
                if (selected == null || !context.mounted) return;
                field.didChange(selected);
                onChanged(selected);
              },
        child: InputDecorator(
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.fieldFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x3,
              vertical: AppSpacing.x2,
            ),
            constraints: const BoxConstraints(minHeight: AppSpacing.x12),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(AppSpacing.radius6),
              ),
              borderSide: BorderSide.none,
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(AppSpacing.radius6),
              ),
              borderSide: BorderSide.none,
            ),
            errorText: field.errorText,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _labelFor(field.value ?? value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: palette.fieldForeground,
                  ),
                ),
              ),
              Icon(
                enabled ? Icons.keyboard_arrow_down_rounded : Iconsax.lock_copy,
                size: AppSpacing.icon16,
                color: palette.fieldForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProspectOptionsSheet<T> extends StatefulWidget {
  final List<AgendaProspectOption<T>> options;
  final T selected;
  final String searchHint;

  const _ProspectOptionsSheet({
    required this.options,
    required this.selected,
    required this.searchHint,
  });

  @override
  State<_ProspectOptionsSheet<T>> createState() =>
      _ProspectOptionsSheetState<T>();
}

class _ProspectOptionsSheetState<T> extends State<_ProspectOptionsSheet<T>> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final normalized = _query.trim().toLowerCase();
    final visible = normalized.isEmpty
        ? widget.options
        : widget.options
              .where(
                (option) => option.label.toLowerCase().contains(normalized),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.x4,
        top: AppSpacing.x4,
        right: AppSpacing.x4,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.x4,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: Column(
          children: [
            TextField(
              key: const ValueKey('agenda-prospect-search'),
              controller: _search,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Iconsax.search_normal_1_copy),
                suffixIcon: _query.isEmpty
                    ? null
                    : AppPressBounce(
                        child: IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(
                        'No se encontraron prospectos',
                        style: AppTypography.body.copyWith(
                          color: palette.sheetInk,
                        ),
                      ),
                    )
                  : ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final option = visible[index];
                        final selected = option.value == widget.selected;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            option.label,
                            style: AppTypography.cardTitle.copyWith(
                              color: palette.sheetInk,
                            ),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  color: palette.brandFill,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, option.value),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
