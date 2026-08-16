import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/ai/models/diff_action.dart';

class DiffApprovalModal extends StatefulWidget {
  final List<DiffAction> actions;
  final Function(List<DiffAction>) onApprove;
  final VoidCallback onDismiss;

  const DiffApprovalModal({
    super.key,
    required this.actions,
    required this.onApprove,
    required this.onDismiss,
  });

  @override
  State<DiffApprovalModal> createState() => _DiffApprovalModalState();
}

class _DiffApprovalModalState extends State<DiffApprovalModal> {
  late List<DiffAction> _actions;

  @override
  void initState() {
    super.initState();
    _actions = List.from(widget.actions);
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _actions.where((a) => a.isSelected).length;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest,
        border: const Border(
          top: BorderSide(color: AppColors.magentaPink, width: 3.0),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(0, -6),
            blurRadius: 16,
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt, color: AppColors.magentaPink, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      'ACCIONES SUGERIDAS POR IA // DIFF',
                      style: AppTypography.labelCaps.copyWith(color: AppColors.magentaPink, fontSize: 11),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.onSurfaceVariant, size: 20),
                  onPressed: widget.onDismiss,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Selecciona las modificaciones que deseas autorizar y guardar en tu base de datos local:',
              style: AppTypography.bodySm,
            ),
            const SizedBox(height: 12),

            // Lista de Acciones con Checkboxes
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _actions.length,
                itemBuilder: (context, index) {
                  final action = _actions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        border: Border.all(
                          color: action.isSelected ? AppColors.electricBlue : AppColors.borderBlack,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: action.isSelected,
                            activeColor: AppColors.magentaPink,
                            onChanged: (val) {
                              setState(() {
                                action.isSelected = val ?? false;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  action.title,
                                  style: AppTypography.bodyLg.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  action.description,
                                  style: AppTypography.bodySm.copyWith(fontSize: 12, color: AppColors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Botones de Aprobación
            Row(
              children: [
                Expanded(
                  child: NeoButton(
                    label: 'DESCARTAR',
                    isSecondary: true,
                    height: 44,
                    onPressed: widget.onDismiss,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: NeoButton(
                    label: 'APROBAR ($selectedCount/${_actions.length})',
                    height: 44,
                    onPressed: selectedCount > 0
                        ? () => widget.onApprove(_actions.where((a) => a.isSelected).toList())
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
