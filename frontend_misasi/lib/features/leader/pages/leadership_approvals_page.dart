import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../member/services/announcement_service.dart';
import '../../member/services/wallet_transfer_service.dart';

class LeadershipApprovalsPage extends StatefulWidget {
  const LeadershipApprovalsPage({required this.accessToken, this.accountant = false, super.key});

  final String? accessToken;
  final bool accountant;

  @override
  State<LeadershipApprovalsPage> createState() =>
      _LeadershipApprovalsPageState();
}

class _LeadershipApprovalsPageState extends State<LeadershipApprovalsPage> {
  late final AnnouncementService service;
  late final WalletTransferService walletService;
  List<Announcement> announcements = const [];
  List<WalletApprovalRequest> transferRequests = const [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    service = AnnouncementService(accessToken: widget.accessToken ?? '');
    walletService = WalletTransferService(accessToken: widget.accessToken ?? '');
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final result = await Future.wait([service.fetchPending(), walletService.fetchRequests()]);
      if (mounted) setState(() {
        announcements = result[0] as List<Announcement>;
        transferRequests = result[1] as List<WalletApprovalRequest>;
      });
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> decideTransfer(WalletApprovalRequest request, String decision) async {
    final note = TextEditingController();
    final needsNote = decision == 'REJECTED' || widget.accountant;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(decision == 'APPROVED' ? 'Approve transfer' : 'Reject transfer'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TZS ${request.amount.toStringAsFixed(0)} → ${request.phone}\n${request.reason}'),
          const SizedBox(height: 12),
          TextField(controller: note, maxLines: 2, decoration: InputDecoration(labelText: needsNote ? 'Short note (required)' : 'Note (optional)')),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (needsNote && note.text.trim().length < 3) return; Navigator.pop(dialogContext, true); }, child: Text(decision == 'APPROVED' ? 'Approve' : 'Reject'))],
      ),
    );
    if (accepted != true) { note.dispose(); return; }
    try { await walletService.decide(id: request.id, decision: decision, note: note.text.trim().isEmpty ? null : note.text.trim()); await load(); }
    catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); }
    finally { note.dispose(); }
  }

  Future<void> approve(Announcement announcement) async {
    try {
      await service.publish(announcement.id);
      if (mounted) {
        setState(
          () => announcements = announcements
              .where((item) => item.id != announcement.id)
              .toList(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement approved and published.')),
        );
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      backgroundColor: deepMaroon,
      foregroundColor: appWhite,
      title: const Text(
        'Pending Approvals',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator(color: gold))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...transferRequests.where((item) => item.status == 'PENDING_APPROVAL').map((item) => _TransferApprovalCard(request: item, onApprove: () => decideTransfer(item, 'APPROVED'), onReject: () => decideTransfer(item, 'REJECTED'))),
              if (transferRequests.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'Wallet transfer history',
                    style: TextStyle(color: deepMaroon, fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
                ...transferRequests.map((item) => _TransferHistoryCard(request: item)),
              ],
              ...announcements.map(
                (announcement) => _AnnouncementApprovalCard(
                  announcement: announcement,
                  onApprove: () => approve(announcement),
                ),
              ),
              const _ApprovalCard(
                icon: Icons.person_add_alt_1_rounded,
                title: 'Member registrations',
                detail: 'Members waiting for review.',
              ),
              const _ApprovalCard(
                icon: Icons.event_note_outlined,
                title: 'Event reports',
                detail: 'Event reports needing approval.',
              ),
              const _ApprovalCard(
                icon: Icons.payments_outlined,
                title: 'Payment requests',
                detail: 'Payment requests needing approval.',
              ),
            ],
          ),
  );
}

class _AnnouncementApprovalCard extends StatelessWidget {
  const _AnnouncementApprovalCard({
    required this.announcement,
    required this.onApprove,
  });

  final Announcement announcement;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: softGold),
    ),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: softGold,
        child: Icon(Icons.campaign_outlined, color: deepMaroon),
      ),
      title: Text(
        announcement.title,
        style: const TextStyle(color: deepMaroon, fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        announcement.body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: ElevatedButton(
        onPressed: onApprove,
        child: const Text('Approve'),
      ),
    ),
  );
}

class _TransferApprovalCard extends StatelessWidget {
  const _TransferApprovalCard({required this.request, required this.onApprove, required this.onReject});
  final WalletApprovalRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite, elevation: 0, margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: gold)),
    child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Icon(Icons.account_balance_wallet_rounded, color: burgundy), const SizedBox(width: 8), Expanded(child: Text('Wallet transfer • ${request.name}', style: const TextStyle(color: deepMaroon, fontWeight: FontWeight.w800)))]),
      const SizedBox(height: 8), Text('TZS ${request.amount.toStringAsFixed(0)} → ${request.phone}', style: const TextStyle(fontWeight: FontWeight.w700)), Text(request.reason, maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 10), Row(children: [Expanded(child: OutlinedButton(onPressed: onReject, child: const Text('Reject'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: onApprove, child: const Text('Approve')))]),
    ])),
  );
}

class _TransferHistoryCard extends StatelessWidget {
  const _TransferHistoryCard({required this.request});
  final WalletApprovalRequest request;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      title: Text(
        'TZS ${request.amount.toStringAsFixed(0)} → ${request.phone}',
        style: const TextStyle(color: deepMaroon, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${request.status} • ${request.approvals.map((item) => '${item['full_name'] ?? 'Leader'}: ${item['decision']}').join(', ')}',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: burgundy),
    ),
  );
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: softGold),
    ),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: softGold,
        child: Icon(icon, color: deepMaroon),
      ),
      title: Text(
        title,
        style: const TextStyle(color: deepMaroon, fontWeight: FontWeight.w800),
      ),
      subtitle: Text(detail),
      trailing: const Icon(Icons.chevron_right_rounded, color: burgundy),
    ),
  );
}
