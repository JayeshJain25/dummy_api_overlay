import 'package:flutter/material.dart';

import '../../models/mock_rule.dart';
import '../../store/mock_rule_store.dart';
import '../theme.dart';

class AddEditRuleScreen extends StatefulWidget {
  const AddEditRuleScreen({super.key, this.rule});

  /// If null, we're creating a new rule. If set, we're editing.
  final MockRule? rule;

  @override
  State<AddEditRuleScreen> createState() => _AddEditRuleScreenState();
}

class _AddEditRuleScreenState extends State<AddEditRuleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _responseController = TextEditingController();
  final _statusController = TextEditingController();

  HttpMethod _method = HttpMethod.get;
  bool _enabled = true;
  bool _saving = false;

  bool get _isEdit => widget.rule != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final r = widget.rule!;
      _urlController.text = r.urlPattern;
      _responseController.text = MockRule.prettyJson(r.responseBody);
      _statusController.text = r.statusCode.toString();
      _method = r.method;
      _enabled = r.enabled;
    } else {
      _statusController.text = '200';
      _responseController.text = '{\n  \n}';
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _responseController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final store = MockRuleStore.instance;
    final rule = MockRule(
      id: _isEdit ? widget.rule!.id : MockRuleStore.generateId(),
      urlPattern: _urlController.text.trim(),
      method: _method,
      statusCode: int.parse(_statusController.text.trim()),
      responseBody: _responseController.text.trim(),
      enabled: _enabled,
      createdAt: _isEdit ? widget.rule!.createdAt : DateTime.now(),
    );

    if (_isEdit) {
      await store.updateRule(rule);
    } else {
      await store.addRule(rule);
    }

    if (mounted) Navigator.of(context).pop();
  }

  void _formatJson() {
    final formatted = MockRule.prettyJson(_responseController.text);
    _responseController.text = formatted;
    _responseController.selection = TextSelection.collapsed(
      offset: formatted.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: DummyApiTheme.surface,
      appBar: _buildAppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomPadding),
          children: [
            const _SectionLabel(label: 'HTTP Method'),
            const SizedBox(height: 8),
            _buildMethodSelector(),
            const SizedBox(height: 20),
            const _SectionLabel(label: 'URL Pattern'),
            const SizedBox(height: 8),
            _buildUrlField(),
            const SizedBox(height: 4),
            _buildUrlHint(),
            const SizedBox(height: 20),
            const _SectionLabel(label: 'Status Code'),
            const SizedBox(height: 8),
            _buildStatusCodeField(),
            const SizedBox(height: 20),
            _buildResponseHeader(),
            const SizedBox(height: 8),
            _buildResponseField(),
            const SizedBox(height: 20),
            _buildEnabledToggle(),
            const SizedBox(height: 32),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded,
            color: DummyApiTheme.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        _isEdit ? 'Edit Rule' : 'New Rule',
        style: const TextStyle(
          color: DummyApiTheme.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: DummyApiTheme.divider),
      ),
    );
  }

  Widget _buildMethodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        border: Border.all(color: DummyApiTheme.divider),
      ),
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: HttpMethod.values.map((m) {
          final selected = _method == m;
          final color = DummyApiTheme.methodColor(m.label);
          return GestureDetector(
            onTap: () => setState(() => _method = m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? color.withAlpha(26) : DummyApiTheme.surface,
                borderRadius:
                    BorderRadius.circular(DummyApiTheme.radiusSm),
                border: Border.all(
                  color: selected ? color : DummyApiTheme.divider,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Text(
                m.label,
                style: TextStyle(
                  color: selected ? color : DummyApiTheme.textSecondary,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUrlField() {
    return _StyledField(
      controller: _urlController,
      hintText: 'https://api.example.com/users',
      keyboardType: TextInputType.url,
      fontFamily: 'monospace',
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'URL pattern is required';
        return null;
      },
    );
  }

  Widget _buildUrlHint() {
    return const Padding(
      padding: EdgeInsets.only(left: 4),
      child: Text(
        'Supports exact URL, URL prefix, or regex pattern',
        style: TextStyle(
          fontSize: 11,
          color: DummyApiTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildStatusCodeField() {
    return _StyledField(
      controller: _statusController,
      hintText: '200',
      keyboardType: TextInputType.number,
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Status code is required';
        final n = int.tryParse(v.trim());
        if (n == null || n < 100 || n > 599) {
          return 'Enter a valid HTTP status code (100–599)';
        }
        return null;
      },
    );
  }

  Widget _buildResponseHeader() {
    return Row(
      children: [
        const _SectionLabel(label: 'Response Body'),
        const Spacer(),
        GestureDetector(
          onTap: _formatJson,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: DummyApiTheme.primaryLight,
              borderRadius:
                  BorderRadius.circular(DummyApiTheme.radiusSm),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_fix_high_rounded,
                    size: 14, color: DummyApiTheme.primary),
                SizedBox(width: 4),
                Text(
                  'Format JSON',
                  style: TextStyle(
                    fontSize: 12,
                    color: DummyApiTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponseField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        border: Border.all(color: DummyApiTheme.divider),
      ),
      child: TextFormField(
        controller: _responseController,
        maxLines: 14,
        minLines: 10,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: DummyApiTheme.textPrimary,
          height: 1.5,
        ),
        decoration: const InputDecoration(
          hintText: '{\n  "key": "value"\n}',
          hintStyle: TextStyle(
            color: DummyApiTheme.textSecondary,
            fontFamily: 'monospace',
            fontSize: 13,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(14),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) {
            return 'Response body is required';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildEnabledToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusLg),
        border: Border.all(color: DummyApiTheme.divider),
      ),
      child: SwitchListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        value: _enabled,
        onChanged: (v) => setState(() => _enabled = v),
        activeColor: DummyApiTheme.primary,
        title: const Text(
          'Enable this rule',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: DummyApiTheme.textPrimary,
          ),
        ),
        subtitle: const Text(
          'When enabled, matching requests will be intercepted',
          style: TextStyle(
            fontSize: 12,
            color: DummyApiTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _saving ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: DummyApiTheme.primary,
          disabledBackgroundColor: DummyApiTheme.primary.withAlpha(128),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
          ),
        ),
        child: _saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                _isEdit ? 'Save Changes' : 'Create Rule',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: DummyApiTheme.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _StyledField extends StatelessWidget {
  const _StyledField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.fontFamily,
    this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final String? fontFamily;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        color: DummyApiTheme.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: DummyApiTheme.textSecondary),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
          borderSide: const BorderSide(color: DummyApiTheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DummyApiTheme.radiusMd),
          borderSide:
              const BorderSide(color: DummyApiTheme.error, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }
}
