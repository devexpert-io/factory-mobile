import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_badge.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshProfile() async {
    setState(() => _isRefreshing = true);
    try {
      await widget.authController.refreshProfile();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil sincronizado con la API.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo actualizar el perfil en este momento.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.authController,
      builder: (context, _) {
        final user = widget.authController.user;
        if (user == null) {
          return const SizedBox.shrink();
        }
        final hasTokens = widget.authController.apiClient.tokens != null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('Mi perfil', style: textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Datos de tu cuenta y resumen de la sesión activa.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.primary50,
                            child: Text(
                              user.avatarInitials,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(user.fullName, style: textTheme.titleLarge),
                                const SizedBox(height: 2),
                                Text(user.email, style: textTheme.bodySmall),
                                const SizedBox(height: 8),
                                StatusBadge(
                                  label: SpanishLabels.roleLabel(user.role),
                                  tone: user.role.isAdmin
                                      ? StatusTone.danger
                                      : user.role.isStaff
                                          ? StatusTone.warning
                                          : StatusTone.info,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text('Resumen de sesión', style: textTheme.titleMedium),
                          const SizedBox(height: 12),
                          _SessionInfoRow(
                            label: 'ID de usuario',
                            value: user.id,
                            mono: true,
                          ),
                          const SizedBox(height: 8),
                          _SessionInfoRow(
                            label: 'Miembro desde',
                            value: SpanishLabels.formatDateEs(user.createdAt),
                          ),
                          const SizedBox(height: 8),
                          _SessionInfoRow(
                            label: 'Servidor API',
                            value: widget.authController.apiClient.baseUrl,
                            mono: true,
                          ),
                          const SizedBox(height: 8),
                          _SessionInfoRow(
                            label: 'Autenticación',
                            value: hasTokens
                                ? 'Bearer JWT + Refresh activo'
                                : 'Sesión en memoria',
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              OutlinedButton.icon(
                                onPressed: _isRefreshing ? null : _refreshProfile,
                                icon: _isRefreshing
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.sync_rounded,
                                        size: 18,
                                      ),
                                label: const Text('Sincronizar perfil'),
                              ),
                              FilledButton.icon(
                                key: const Key('profile_logout_button'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.dangerText,
                                ),
                                onPressed: widget.authController.isBusy
                                    ? null
                                    : () => widget.authController.logout(),
                                icon: const Icon(Icons.logout_rounded, size: 18),
                                label: const Text('Cerrar sesión'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SessionInfoRow extends StatelessWidget {
  const _SessionInfoRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: mono
                ? FactoryCampusTheme.monoStyle.copyWith(fontSize: 12.5)
                : Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
