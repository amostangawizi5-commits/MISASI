import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../services/contribution_service.dart';

class MemberContributionsPage extends StatefulWidget {
  const MemberContributionsPage({required this.accessToken, super.key});

  final String? accessToken;

  @override
  State<MemberContributionsPage> createState() =>
      _MemberContributionsPageState();
}

class _MemberContributionsPageState extends State<MemberContributionsPage> {
  late final ContributionService service;
  List<Contribution> contributions = const [];
  List<ContributionBalance> balances = const [];
  List<ContributionPayment> payments = const [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    service = ContributionService(accessToken: widget.accessToken ?? '');
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final items = await service.fetchActive();
      final itemBalances = await Future.wait(
        items.map((item) => service.fetchBalance(item.id)),
      );
      final history = await service.fetchMyPayments();
      if (mounted)
        setState(() {
          contributions = items;
          balances = itemBalances;
          payments = history;
        });
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pay(
    Contribution contribution,
    ContributionBalance balance,
  ) async {
    final amountController = TextEditingController(
      text: balance.outstanding.toStringAsFixed(0),
    );
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: .4,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
          ),
          child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pay Contribution',
                      style: TextStyle(
                        color: deepMaroon,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                contribution.title,
                style: const TextStyle(color: appDark, fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile phone number',
                  hintText: '0714 123 456',
                  prefixIcon: Icon(Icons.phone_android_rounded),
                ),
                validator: (value) => value == null || value.trim().length < 9
                    ? 'Enter a valid Tanzania mobile number'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount (TZS)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) => double.tryParse(value ?? '') == null
                    ? 'Enter amount'
                    : null,
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Network will be detected automatically. A payment prompt will appear on your phone; enter your PIN on the phone, never in this app.',
                  style: TextStyle(color: appDark, fontSize: 10),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (formKey.currentState?.validate() == true)
                      Navigator.pop(sheetContext, true);
                  },
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('PAY NOW'),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
    if (confirmed != true) {
      amountController.dispose();
      phoneController.dispose();
      return;
    }
    try {
      final result = await service.initiatePush(
        contributionId: contribution.id,
        phone: phoneController.text.trim(),
        amount: double.parse(amountController.text),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
        load();
      }
      await waitForConfirmation(result.paymentId);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      amountController.dispose();
      phoneController.dispose();
    }
  }

  Future<void> waitForConfirmation(String paymentId) async {
    for (var attempt = 0; attempt < 12; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!mounted) return;
      final history = await service.fetchMyPayments();
      final payment = history.where((item) => item.id == paymentId).firstOrNull;
      if (payment?.status == 'VERIFIED') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment successful. Receipt: ${payment?.receipt ?? payment?.reference}')),
          );
          load();
        }
        return;
      }
      if (payment?.status == 'REJECTED') return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPaid = balances.fold<double>(
      0,
      (sum, balance) => sum + balance.paid,
    );
    final totalRequired = balances.fold<double>(
      0,
      (sum, balance) => sum + balance.requiredAmount,
    );
    final totalCollected = contributions.fold<double>(
      0,
      (sum, item) => sum + item.collected,
    );
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: deepMaroon,
        foregroundColor: appWhite,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text(
          'Michango',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(onPressed: load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : RefreshIndicator(
              color: gold,
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SummaryCard(
                    totalPaid: totalPaid,
                    totalRequired: totalRequired,
                    groupTotal: totalCollected,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Michango inayotakiwa',
                    style: TextStyle(
                      color: deepMaroon,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (contributions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('Hakuna mchango active kwa sasa.'),
                      ),
                    ),
                  for (var index = 0; index < contributions.length; index++)
                    _ContributionCard(
                      contribution: contributions[index],
                      balance: balances[index],
                      onPay: () => pay(contributions[index], balances[index]),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'Historia ya miamala',
                    style: TextStyle(
                      color: deepMaroon,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (payments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Bado hakuna miamala.')),
                    ),
                  for (final payment in payments)
                    _PaymentTile(payment: payment),
                ],
              ),
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totalPaid,
    required this.totalRequired,
    required this.groupTotal,
  });
  final double totalPaid;
  final double totalRequired;
  final double groupTotal;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: deepMaroon,
      borderRadius: BorderRadius.circular(19),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MICHANGO YANGU',
          style: TextStyle(
            color: softGold,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'TZS ${totalPaid.toStringAsFixed(0)} / ${totalRequired.toStringAsFixed(0)}',
          style: const TextStyle(
            color: appWhite,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 13),
        LinearProgressIndicator(
          value: totalRequired == 0
              ? 0
              : (totalPaid / totalRequired).clamp(0, 1),
          minHeight: 7,
          backgroundColor: burgundy,
          color: gold,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        const SizedBox(height: 11),
        Text(
          'Total ya kikundi iliyokusanywa: TZS ${groupTotal.toStringAsFixed(0)}',
          style: const TextStyle(color: softGold, fontSize: 11),
        ),
      ],
    ),
  );
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({
    required this.contribution,
    required this.balance,
    required this.onPay,
  });
  final Contribution contribution;
  final ContributionBalance balance;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: softGold),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  contribution.title,
                  style: const TextStyle(
                    color: deepMaroon,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'TZS ${balance.paid.toStringAsFixed(0)} / ${balance.requiredAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: burgundy,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: balance.requiredAmount == 0
                ? 0
                : (balance.paid / balance.requiredAmount).clamp(0, 1),
            minHeight: 6,
            color: gold,
            backgroundColor: softGold,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: balance.outstanding <= 0 ? null : onPay,
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: Text(
                balance.outstanding <= 0 ? 'Imekamilika' : 'Pay Contribution',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});
  final ContributionPayment payment;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: softGold,
        child: Icon(
          payment.status == 'VERIFIED'
              ? Icons.check_rounded
              : Icons.hourglass_top_rounded,
          color: deepMaroon,
        ),
      ),
      title: Text(
        payment.title,
        style: const TextStyle(
          color: deepMaroon,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        [
          payment.provider,
          payment.status,
          if (payment.receipt != null) 'Receipt: ${payment.receipt}',
        ].whereType<String>().join(' • '),
        style: const TextStyle(color: appDark, fontSize: 10),
      ),
      trailing: Text(
        'TZS ${payment.amount.toStringAsFixed(0)}',
        style: const TextStyle(
          color: burgundy,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
