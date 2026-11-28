import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/asset.dart';
import '../providers/portfolio_provider.dart';

class EditAssetDialog extends ConsumerStatefulWidget {
  final PortfolioAsset? asset;

  const EditAssetDialog({super.key, this.asset});

  @override
  ConsumerState<EditAssetDialog> createState() => _EditAssetDialogState();
}

class _EditAssetDialogState extends ConsumerState<EditAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _unitsController;
  late final TextEditingController _navController;
  late final TextEditingController _schemeCodeController;
  late final TextEditingController _manualValController;

  late AssetCategory _category;
  late AssetType _type;
  late bool _isMutualFund;

  @override
  void initState() {
    super.initState();
    final a = widget.asset;
    _nameController = TextEditingController(text: a?.name ?? '');
    _unitsController = TextEditingController(text: a?.units?.toString() ?? '');
    _navController = TextEditingController(text: a?.nav?.toString() ?? '');
    _schemeCodeController = TextEditingController(text: a?.schemeCode ?? '');
    _manualValController = TextEditingController(
      text: a?.manualValue != null && a!.manualValue > 0 ? a.manualValue.toString() : '',
    );
    _category = a?.category ?? AssetCategory.equity;
    _type = a?.type ?? AssetType.mutualFund;
    _isMutualFund = a?.isMutualFund ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitsController.dispose();
    _navController.dispose();
    _schemeCodeController.dispose();
    _manualValController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.asset != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Asset' : 'Add Asset'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Asset Name',
                  hintText: 'e.g. UTI Nifty 50 Index Fund',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an asset name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<AssetCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(value: AssetCategory.equity, child: Text('Equity')),
                        DropdownMenuItem(value: AssetCategory.debt, child: Text('Debt')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _category = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<AssetType>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: const [
                        DropdownMenuItem(value: AssetType.mutualFund, child: Text('Mutual Fund')),
                        DropdownMenuItem(value: AssetType.epf, child: Text('EPF')),
                        DropdownMenuItem(value: AssetType.ppf, child: Text('PPF')),
                        DropdownMenuItem(value: AssetType.fixedDeposit, child: Text('FD')),
                        DropdownMenuItem(value: AssetType.other, child: Text('Other')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _type = val;
                            _isMutualFund = val == AssetType.mutualFund;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isMutualFund) ...[
                TextFormField(
                  controller: _unitsController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Units',
                    hintText: 'e.g. 45094.999',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter valid units (> 0)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _navController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'NAV (₹)',
                    hintText: 'e.g. 178.598',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter valid NAV (> 0)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _schemeCodeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'AMFI Scheme Code (optional)',
                    hintText: 'e.g. 120716',
                  ),
                ),
              ] else ...[
                TextFormField(
                  controller: _manualValController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Current Value (₹)',
                    hintText: 'e.g. 2453733',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed < 0) {
                      return 'Enter a valid value';
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (isEditing)
          TextButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Asset?'),
                  content: Text('Are you sure you want to delete "${widget.asset!.name}"?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                ref.read(portfolioProvider.notifier).deleteAsset(widget.asset!.id);
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final name = _nameController.text.trim();

            final double? units = double.tryParse(_unitsController.text.trim());
            final double? nav = double.tryParse(_navController.text.trim());
            final String schemeCode = _schemeCodeController.text.trim();
            final double manualVal = double.tryParse(_manualValController.text.trim()) ?? 0.0;

            final updated = PortfolioAsset(
              id: widget.asset?.id ?? 'asset_${DateTime.now().millisecondsSinceEpoch}',
              name: name,
              category: _category,
              type: _type,
              units: _isMutualFund ? units : null,
              nav: _isMutualFund ? nav : null,
              schemeCode: _isMutualFund && schemeCode.isNotEmpty ? schemeCode : null,
              manualValue: _isMutualFund ? 0.0 : manualVal,
              lastUpdated: DateTime.now(),
            );

            ref.read(portfolioProvider.notifier).updateAsset(updated);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
