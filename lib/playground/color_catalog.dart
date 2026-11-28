// Semantic colours copied from the Penpot tokens; used by the playground.
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

typedef ColorEntry = (String token, Color color);

/// Semantic colours grouped by role (bg, action, text, border, icon).
Map<String, List<ColorEntry>> colorCatalog(AppColors c) => {
  'bg': [
    ('bg.canvas', c.bgCanvas),
    ('bg.surface', c.bgSurface),
    ('bg.subtle', c.bgSubtle),
    ('bg.inverse', c.bgInverse),
    ('bg.overlay', c.bgOverlay),
    ('bg.accent-subtle', c.bgAccentSubtle),
    ('bg.danger-subtle', c.bgDangerSubtle),
    ('bg.success-subtle', c.bgSuccessSubtle),
    ('bg.warning-subtle', c.bgWarningSubtle),
  ],
  'action': [
    ('action.primary', c.actionPrimary),
    ('action.primary-pressed', c.actionPrimaryPressed),
    ('action.primary-disabled', c.actionPrimaryDisabled),
    ('action.secondary', c.actionSecondary),
    ('action.secondary-pressed', c.actionSecondaryPressed),
    ('action.inverse', c.actionInverse),
    ('action.inverse-pressed', c.actionInversePressed),
    ('action.danger', c.actionDanger),
    ('action.danger-pressed', c.actionDangerPressed),
    ('action.tertiary-pressed', c.actionTertiaryPressed),
  ],
  'text': [
    ('text.primary', c.textPrimary),
    ('text.secondary', c.textSecondary),
    ('text.tertiary', c.textTertiary),
    ('text.disabled', c.textDisabled),
    ('text.brand', c.textBrand),
    ('text.on-primary', c.textOnPrimary),
    ('text.on-secondary', c.textOnSecondary),
    ('text.on-inverse', c.textOnInverse),
    ('text.on-danger', c.textOnDanger),
    ('text.danger', c.textDanger),
    ('text.success', c.textSuccess),
    ('text.link', c.textLink),
    ('text.warning', c.textWarning),
  ],
  'border': [
    ('border.default', c.borderDefault),
    ('border.strong', c.borderStrong),
    ('border.focus', c.borderFocus),
    ('border.danger', c.borderDanger),
    ('border.inverse', c.borderInverse),
  ],
  'icon': [
    ('icon.primary', c.iconPrimary),
    ('icon.secondary', c.iconSecondary),
    ('icon.disabled', c.iconDisabled),
  ],
};
