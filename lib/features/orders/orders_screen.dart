import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({
    super.key,
    required this.apiClient,
    required this.currentUser,
  });

  final FactoryApiClient apiClient;
  final User currentUser;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _statusFilter;
  List<Order> _orders = const <Order>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await widget.apiClient.listOrders(status: _statusFilter);
      if (!mounted) {
        return;
      }
      setState(() {
        _orders = response.items;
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
        _error = 'No se pudieron cargar los pedidos.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openOrderDetail(Order order) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailScreen(
          apiClient: widget.apiClient,
          orderId: order.id,
          currentUser: widget.currentUser,
          initialOrderNumber: order.orderNumber,
        ),
      ),
    );
    if (mounted) {
      await _loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.currentUser.role.isAdmin
                            ? 'Pedidos del campus'
                            : 'Mis pedidos',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Consulta tus compras, abona cuotas programadas y descarga facturas simplificadas.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: <Widget>[
                            ChoiceChip(
                              label: const Text('Todos'),
                              selected: _statusFilter == null,
                              onSelected: (_) {
                                setState(() => _statusFilter = null);
                                _loadOrders();
                              },
                            ),
                            const SizedBox(width: 8),
                            for (final status in OrderStatus.values) ...<Widget>[
                              ChoiceChip(
                                label:
                                    Text(SpanishLabels.orderStatus(status).$1),
                                selected: _statusFilter == status,
                                onSelected: (selected) {
                                  setState(() {
                                    _statusFilter = selected ? status : null;
                                  });
                                  _loadOrders();
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: LoadingView(message: 'Cargando pedidos…'),
            )
          else if (_error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorRetryView(message: _error!, onRetry: _loadOrders),
            )
          else if (_orders.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: 'No hay pedidos registrados',
                subtitle:
                    'Cuando te matricules en un curso verás aquí el recibo, las cuotas y la factura.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < _orders.length; i++) ...<Widget>[
                          _OrderCard(
                            order: _orders[i],
                            showBuyer: widget.currentUser.role.isAdmin,
                            onTap: () => _openOrderDetail(_orders[i]),
                          ),
                          if (i < _orders.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.showBuyer,
    required this.onTap,
  });

  final Order order;
  final bool showBuyer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: Key('order_card_${order.id}'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FactoryCampusTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      order.orderNumber,
                      style: FactoryCampusTheme.monoStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary700,
                      ),
                    ),
                  ),
                  StatusBadge.fromTuple(
                    SpanishLabels.orderStatus(order.status),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(order.courseTitle, style: textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(
                '${order.editionName} · ${SpanishLabels.paymentPlanLabel(order.paymentPlan)}'
                '${order.couponCode != null ? ' · Cupón ${order.couponCode}' : ''}',
                style: textTheme.bodySmall,
              ),
              if (showBuyer) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  '${order.buyerName} (${order.buyerEmail})',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      MoneyText(
                        cents: order.totalCents,
                        useMonospace: true,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 22),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Pagado',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      MoneyText(
                        cents: order.paidCents,
                        useMonospace: true,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentTeal,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    SpanishLabels.formatDateEs(order.createdAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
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
