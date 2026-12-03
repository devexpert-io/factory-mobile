import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';

/// Displays the UTF-8 completion certificate fetched from
/// `GET /api/v1/enrollments/{enrollmentId}/certificate`.
class CertificateDialog extends StatefulWidget {
  const CertificateDialog({
    super.key,
    required this.apiClient,
    required this.enrollmentId,
    required this.courseTitle,
    required this.studentName,
  });

  final FactoryApiClient apiClient;
  final String enrollmentId;
  final String courseTitle;
  final String studentName;

  static Future<void> show({
    required BuildContext context,
    required FactoryApiClient apiClient,
    required String enrollmentId,
    required String courseTitle,
    required String studentName,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => CertificateDialog(
        apiClient: apiClient,
        enrollmentId: enrollmentId,
        courseTitle: courseTitle,
        studentName: studentName,
      ),
    );
  }

  @override
  State<CertificateDialog> createState() => _CertificateDialogState();
}

class _CertificateDialogState extends State<CertificateDialog> {
  String _format = 'text';
  String? _content;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCertificate();
  }

  Future<void> _loadCertificate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final text = await widget.apiClient.downloadCertificate(
        widget.enrollmentId,
        format: _format,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _content = text;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'No se pudo descargar el certificado.';
        _isLoading = false;
      });
    }
  }

  Future<void> _copyToClipboard() async {
    final content = _content;
    if (content == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Certificado copiado al portapapeles.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentTealSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.accentTeal.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.accentTeal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Certificado de finalización',
                          style: textTheme.titleLarge,
                        ),
                        Text(
                          '${widget.studentName} · ${widget.courseTitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const StatusBadge(
                    label: '100 % completado',
                    tone: StatusTone.success,
                    icon: Icons.verified_outlined,
                  ),
                  const Spacer(),
                  ChoiceChip(
                    label: const Text('Texto UTF-8'),
                    selected: _format == 'text',
                    onSelected: (_) {
                      if (_format != 'text') {
                        setState(() => _format = 'text');
                        _loadCertificate();
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('HTML'),
                    selected: _format == 'html',
                    onSelected: (_) {
                      if (_format != 'html') {
                        setState(() => _format = 'html');
                        _loadCertificate();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const LoadingView(message: 'Generando certificado UTF-8…')
                    : _error != null
                        ? ErrorRetryView(
                            message: _error!,
                            onRetry: _loadCertificate,
                          )
                        : Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.canvas,
                              borderRadius: BorderRadius.circular(
                                FactoryCampusTheme.controlRadius,
                              ),
                              border:
                                  Border.all(color: AppColors.borderDefault),
                            ),
                            child: SingleChildScrollView(
                              child: SelectableText(
                                _content ?? '',
                                key: const Key('certificate_content_text'),
                                style: FactoryCampusTheme.monoStyle.copyWith(
                                  fontSize: 13,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _content != null ? _copyToClipboard : null,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copiar'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
