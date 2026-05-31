import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/mock_rule.dart';
import '../../store/mock_rule_store.dart';
import '../theme.dart';
import '../widgets/method_badge.dart';
import 'add_edit_rule_screen.dart';

class MockRulesScreen extends StatefulWidget {
  const MockRulesScreen({super.key});

  @override
  State<MockRulesScreen> createState() => _MockRulesScreenState();
}

class _MockRulesScreenState extends State<MockRulesScreen> {
  final MockRuleStore _store = MockRuleStore.instance;
  String _search = '';

  List<MockRule> get _filtered {
    final q = _search.toLowerCase();
    if (q.isEmpty) return _store.rules;
    return _store.rules
        .where((r) =>
            r.urlPattern.toLowerCase().contains(q) ||
            r.method.label.toLowerCase().contains(q))
        .toList();
  }

  void _openAdd() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditRuleScreen()),
    );
  }

  void _openEdit(MockRule rule) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditRuleScreen(rule: rule)),
    );
  }

  Future<void> _deleteRule(MockRule rule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        ),
        title: const Text('Delete rule?'),
        content: Text(
          'This will permanently remove the mock for:\n${rule.urlPattern}',
          style: const TextStyle(color: DummyApiTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor: DummyApiTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _store.deleteRule(rule.id);
    }
  }

  void _showExport() {
    final json = _store.exportJson();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        ),
        title: const Text('Export Rules'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: DummyApiTheme.textPrimary,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              Navigator.pop(ctx);
              _showSnack('Copied to clipboard');
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showImport() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        ),
        title: const Text('Import Rules'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste JSON array here...',
            border: OutlineInputBorder(),
          ),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final count =
                    await _store.importJson(controller.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                _showSnack('Imported $count rule(s)');
              } catch (e) {
                _showSnack('Invalid JSON format');
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final rules = _filtered;
        final enabledCount = _store.rules.where((r) => r.enabled).length;

        return Scaffold(
          backgroundColor: DummyApiTheme.surface,
          appBar: _buildAppBar(enabledCount),
          body: Column(
            children: [
              _buildMasterToggle(),
              _buildSearchBar(),
              Expanded(
                child: rules.isEmpty
                    ? _buildEmptyState()
                    : _buildRuleList(rules),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAdd,
            backgroundColor: DummyApiTheme.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Add Rule',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(int enabledCount) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded, color: DummyApiTheme.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mock API Rules',
            style: TextStyle(
              color: DummyApiTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '$enabledCount of ${_store.rules.length} active',
            style: const TextStyle(
              color: DummyApiTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded,
              color: DummyApiTheme.textPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
          ),
          onSelected: (value) {
            if (value == 'export') _showExport();
            if (value == 'import') _showImport();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.upload_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('Export JSON'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'import',
              child: Row(
                children: [
                  Icon(Icons.download_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('Import JSON'),
                ],
              ),
            ),
          ],
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: DummyApiTheme.divider),
      ),
    );
  }

  Widget _buildMasterToggle() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        border: Border.all(color: DummyApiTheme.divider),
      ),
      child: SwitchListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        value: _store.overlayEnabled,
        onChanged: (v) => _store.setOverlayEnabled(v),
        activeColor: DummyApiTheme.primary,
        title: const Text(
          'Mock Interception',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: DummyApiTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          _store.overlayEnabled
              ? 'Enabled — matching requests are intercepted'
              : 'Disabled — all requests go to real APIs',
          style: TextStyle(
            fontSize: 12,
            color: _store.overlayEnabled
                ? DummyApiTheme.success
                : DummyApiTheme.textSecondary,
          ),
        ),
        secondary: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _store.overlayEnabled
                ? DummyApiTheme.primaryLight
                : DummyApiTheme.divider,
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusSm),
          ),
          child: Icon(
            _store.overlayEnabled
                ? Icons.electric_bolt_rounded
                : Icons.electric_bolt_outlined,
            color: _store.overlayEnabled
                ? DummyApiTheme.primary
                : DummyApiTheme.textSecondary,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: 'Search by URL or method...',
          hintStyle: const TextStyle(
              color: DummyApiTheme.textSecondary, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded,
              color: DummyApiTheme.textSecondary, size: 20),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
            borderSide: const BorderSide(color: DummyApiTheme.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
            borderSide: const BorderSide(color: DummyApiTheme.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
            borderSide:
                const BorderSide(color: DummyApiTheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = _search.isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: DummyApiTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasSearch ? Icons.search_off_rounded : Icons.api_rounded,
                size: 48,
                color: DummyApiTheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasSearch ? 'No matching rules' : 'No mock rules yet',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DummyApiTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasSearch
                  ? 'Try a different search term'
                  : 'Tap "Add Rule" to create your first mock API response',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: DummyApiTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleList(List<MockRule> rules) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: rules.length,
      itemBuilder: (context, index) => _RuleCard(
        rule: rules[index],
        onToggle: () => _store.toggleRule(rules[index].id),
        onEdit: () => _openEdit(rules[index]),
        onDelete: () => _deleteRule(rules[index]),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.rule,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final MockRule rule;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusColor = DummyApiTheme.statusColor(rule.statusCode);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: rule.enabled ? 1.0 : 0.55,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
            border: Border.all(
              color: rule.enabled
                  ? DummyApiTheme.primary.withAlpha(51)
                  : DummyApiTheme.divider,
              width: rule.enabled ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MethodBadge(method: rule.method),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rule.urlPattern,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: DummyApiTheme.textPrimary,
                            fontFamily: 'monospace',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 40,
                          height: 24,
                          decoration: BoxDecoration(
                            color: rule.enabled
                                ? DummyApiTheme.primary
                                : DummyApiTheme.divider,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 200),
                            alignment: rule.enabled
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StatusChip(statusCode: rule.statusCode, color: statusColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _previewBody(rule.responseBody),
                          style: const TextStyle(
                            fontSize: 12,
                            color: DummyApiTheme.textSecondary,
                            fontFamily: 'monospace',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onDelete,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: DummyApiTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _previewBody(String body) {
    final trimmed = body.trim();
    if (trimmed.length <= 60) return trimmed;
    return '${trimmed.substring(0, 57)}...';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.statusCode, required this.color});

  final int statusCode;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusSm),
        border: Border.all(color: color.withAlpha(77), width: 1),
      ),
      child: Text(
        '$statusCode',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
