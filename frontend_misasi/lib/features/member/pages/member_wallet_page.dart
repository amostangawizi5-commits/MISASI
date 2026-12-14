import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../services/wallet_transfer_service.dart';

class MemberWalletPage extends StatefulWidget {
  const MemberWalletPage({required this.accessToken, this.canTransfer = false, super.key});
  final String accessToken;
  final bool canTransfer;

  @override
  State<MemberWalletPage> createState() => _MemberWalletPageState();
}

class _MemberWalletPageState extends State<MemberWalletPage> {
  late final WalletTransferService service;
  WalletSummary? summary;
  bool loading = true;

  @override
  void initState() { super.initState(); service = WalletTransferService(accessToken: widget.accessToken); load(); }

  Future<void> load() async {
    setState(() => loading = true);
    try { final value = await service.fetchWallet(); if (mounted) setState(() => summary = value); }
    catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); }
    finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> createTransfer() async {
    final phone = TextEditingController();
    final amount = TextEditingController();
    final reason = TextEditingController();
    final key = GlobalKey<FormState>();
    final accepted = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, enableDrag: false,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: .48,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.viewInsetsOf(sheetContext).bottom + 18),
          child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [const Expanded(child: Text('Request wallet transfer', style: TextStyle(color: deepMaroon, fontSize: 18, fontWeight: FontWeight.w800))), IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close_rounded))]),
            TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Recipient mobile number', prefixIcon: Icon(Icons.phone_android_rounded)), validator: (value) => value == null || value.trim().length < 9 ? 'Enter a valid phone number' : null),
            const SizedBox(height: 8),
            TextFormField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (TZS)', prefixIcon: Icon(Icons.payments_outlined)), validator: (value) => double.tryParse(value ?? '') == null ? 'Enter amount' : null),
            const SizedBox(height: 8),
            TextFormField(controller: reason, maxLines: 2, decoration: const InputDecoration(labelText: 'Reason / description', prefixIcon: Icon(Icons.notes_rounded)), validator: (value) => value == null || value.trim().length < 5 ? 'Enter a short reason' : null),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: () { if (key.currentState?.validate() == true) Navigator.pop(sheetContext, true); }, icon: const Icon(Icons.send_rounded), label: const Text('SEND FOR APPROVAL'))),
          ])),
        ),
      ),
    );
    if (accepted != true) { phone.dispose(); amount.dispose(); reason.dispose(); return; }
    try { await service.createTransfer(phone: phone.text.trim(), amount: double.parse(amount.text), reason: reason.text.trim()); if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request sent. Leaders must approve before any money moves.'))); load(); } }
    catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); }
    finally { phone.dispose(); amount.dispose(); reason.dispose(); }
  }

  @override
  Widget build(BuildContext context) {
    final data = summary;
    final entries = data?.entries ?? const <WalletEntry>[];
    final requests = data?.requests ?? const <WalletTransferRequest>[];
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: deepMaroon,
        foregroundColor: appWhite,
        title: const Text('Wallet', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh_rounded))],
      ),
      floatingActionButton: widget.canTransfer
          ? FloatingActionButton.extended(
              backgroundColor: gold,
              foregroundColor: deepMaroon,
              onPressed: createTransfer,
              icon: const Icon(Icons.send_to_mobile_rounded),
              label: const Text('TRANSFER'),
            )
          : null,
      body: loading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : RefreshIndicator(
              color: gold,
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: deepMaroon,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AVAILABLE WALLET BALANCE',
                          style: TextStyle(
                            color: softGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'TZS ${(data?.available ?? 0).toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: appWhite,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.canTransfer
                              ? 'Transfers require approval from every authorized leader.'
                              : 'Unaweza kuona salio na historia; kutoa fedha ni kwa viongozi walioidhinishwa tu.',
                          style: const TextStyle(color: softGold, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Transaction history',
                    style: TextStyle(
                      color: deepMaroon,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No wallet transactions yet.'),
                    ),
                  ...entries.map(
                    (entry) => Card(
                      color: appWhite,
                      elevation: 0,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: entry.type == 'CREDIT'
                              ? softGold
                              : const Color(0xFFFFE0E6),
                          child: Icon(
                            entry.type == 'CREDIT'
                                ? Icons.south_west_rounded
                                : Icons.north_east_rounded,
                            color: deepMaroon,
                          ),
                        ),
                        title: Text(
                          entry.description,
                          style: const TextStyle(
                            color: deepMaroon,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(entry.reference ?? ''),
                        trailing: Text(
                          '${entry.type == 'CREDIT' ? '+' : '-'} TZS ${entry.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: burgundy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (requests.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Transfer requests',
                      style: TextStyle(
                        color: deepMaroon,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...requests.map(
                      (item) => Card(
                        color: appWhite,
                        elevation: 0,
                        child: ListTile(
                          title: Text(
                            'TZS ${item.amount.toStringAsFixed(0)} → ${item.phone}',
                          ),
                          subtitle: Text(item.reason),
                          trailing: Text(
                            item.status,
                            style: const TextStyle(
                              color: burgundy,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
