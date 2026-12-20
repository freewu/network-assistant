import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'route_draw.dart';
import 'route_draw_lang.dart';
import 'route_draw_strings.dart';

/// 「路由路径绘图器」：按路由表画出转发路径，演示最长前缀匹配。
class RouteDrawPage extends StatefulWidget {
  const RouteDrawPage({super.key});

  @override
  State<RouteDrawPage> createState() => _RouteDrawPageState();
}

class _RouteDrawPageState extends State<RouteDrawPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('route_draw');
  late final TextEditingController _dest = _draft.controller(
    'dest',
    '10.1.2.55',
  );
  late final TextEditingController _table = _draft.controller(
    'table',
    kRouteDrawSample,
  );

  String _t(String key) => toolStr(kRouteDrawStrings, key);

  String _tf(String key, List<Object> args) =>
      toolStrF(kRouteDrawStrings, key, args);

  @override
  void dispose() {
    _dest.dispose();
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parseRouteLines(_table.text);
    final lookup = lookupRoute(_dest.text, parsed.routes);
    final steps = routePathSteps(
      lookup.destination,
      lookup.matched,
      t: _t,
      tf: _tf,
    );
    return ToolPage(
      title: toolText(kRouteDrawLang).name,
      icon: Icons.alt_route_rounded,
      children: [
        ToolSection(
          title: _t('destination'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                controller: _dest,
                hint: '10.1.2.55',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              if (lookup.invalidDestination)
                ToolHint(_t('invalidDest'), tone: ToolHintTone.error)
              else if (lookup.matched != null)
                ToolHint(
                  _tf('best', [lookup.matched!.cidr]),
                  tone: ToolHintTone.info,
                  icon: Icons.check_circle_outline_rounded,
                )
              else
                ToolHint(_t('noMatch'), tone: ToolHintTone.error),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('path'),
          icon: Icons.alt_route_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final (index, step) in steps.indexed) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: index == 1 && lookup.matched != null
                            ? AppColors.tertiary.withValues(alpha: 0.12)
                            : AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: index == 1 && lookup.matched != null
                              ? AppColors.tertiary
                              : AppColors.primary.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        step,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: index == 1 && lookup.matched != null
                              ? AppColors.tertiary
                              : AppColors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (index < steps.length - 1)
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                  ],
                ],
              ),
              if (parsed.invalid.isNotEmpty) ...[
                const SizedBox(height: 10),
                ToolHint(
                  _tf('invalid', [parsed.invalid.join(', ')]),
                  tone: ToolHintTone.warning,
                ),
              ],
              if (parsed.duplicateCidrs.isNotEmpty) ...[
                const SizedBox(height: 10),
                ToolHint(
                  _tf('duplicate', [parsed.duplicateCidrs.join(', ')]),
                  tone: ToolHintTone.warning,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('candidates'),
          icon: Icons.table_rows_outlined,
          headers: [
            _t('route'),
            _t('nextHop'),
            _t('metric'),
            _t('iface'),
            _t('result'),
          ],
          flex: const [4, 3, 2, 2, 3],
          rows: [
            for (final candidate in lookup.candidates)
              [
                ToolCell(
                  candidate.route.cidr,
                  mono: true,
                  color: candidate.longest ? AppColors.tertiary : null,
                ),
                ToolCell(candidate.route.nextHop, mono: true),
                ToolCell('${candidate.route.metric}', mono: true),
                ToolCell(candidate.route.iface),
                ToolCell(
                  candidate.longest
                      ? _t('longest')
                      : candidate.matched
                      ? _t('hit')
                      : _t('miss'),
                  color: candidate.longest
                      ? AppColors.tertiary
                      : candidate.matched
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ],
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('table'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _table,
            minLines: 6,
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}
