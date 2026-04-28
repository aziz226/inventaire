import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/contact.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/models/transaction.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../contacts/presentation/providers/contacts_providers.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../providers/transactions_providers.dart';

const _paymentMethods = [
  'Espèces',
  'Carte',
  'Virement',
  'Chèque',
  'Mobile Money',
];

/// Ligne éditable en mémoire (avant envoi au repository).
class _LineDraft {
  _LineDraft();

  String? productId;
  String productName = '';
  int quantity = 1;
  double unitPrice = 0;

  double get subtotal => quantity * unitPrice;

  TransactionLine toModel() => TransactionLine(
        productId: productId,
        productName: productName,
        quantity: quantity,
        unitPrice: unitPrice,
      );
}

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({super.key, required this.kind});
  final TransactionKind kind;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _reference = TextEditingController();
  final _tax = TextEditingController(text: '0');
  final _notes = TextEditingController();
  String? _contactId;
  String? _contactName;
  DateTime _date = DateTime.now();
  String _paymentMethod = _paymentMethods.first;
  late TransactionStatus _status;
  final List<_LineDraft> _lines = [_LineDraft()];
  bool _submitting = false;
  bool _initialized = false;

  // Alias pratiques
  bool get _isPurchase => widget.kind == TransactionKind.purchase;
  String get _title => switch (widget.kind) {
        TransactionKind.sale => 'Vente',
        TransactionKind.purchase => 'Achat',
        TransactionKind.invoice => 'Facture',
      };
  String get _basePath => switch (widget.kind) {
        TransactionKind.sale => '/sales',
        TransactionKind.purchase => '/purchases',
        TransactionKind.invoice => '/invoices',
      };
  String get _listLabel => switch (widget.kind) {
        TransactionKind.sale => 'Ventes',
        TransactionKind.purchase => 'Achats',
        TransactionKind.invoice => 'Factures',
      };

  ContactKind get _contactKind =>
      _isPurchase ? ContactKind.supplier : ContactKind.customer;

  @override
  void initState() {
    super.initState();
    _status = TransactionStatus.forKind(widget.kind).first;
  }

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    _reference.text =
        ref.read(transactionsRepositoryProvider).generateReference(widget.kind);
  }

  @override
  void dispose() {
    _reference.dispose();
    _tax.dispose();
    _notes.dispose();
    super.dispose();
  }

  double get _subtotal =>
      _lines.fold<double>(0, (a, l) => a + l.subtotal);
  int get _itemCount =>
      _lines.fold<int>(0, (a, l) => a + l.quantity);
  double get _taxValue => double.tryParse(_tax.text.replaceAll(',', '.')) ?? 0;
  double get _total => _subtotal + _taxValue;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_contactId == null) {
      _showError(_isPurchase
          ? 'Choisissez un fournisseur.'
          : 'Choisissez un client.');
      return;
    }
    if (_lines.isEmpty || _lines.every((l) => l.productName.isEmpty)) {
      _showError('Ajoutez au moins une ligne de produit.');
      return;
    }
    final validLines =
        _lines.where((l) => l.productName.isNotEmpty && l.quantity > 0).toList();
    if (validLines.isEmpty) {
      _showError('Au moins une ligne valide est requise.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final header = Transaction(
        id: '',
        kind: widget.kind,
        reference: _reference.text.trim(),
        contactId: _contactId,
        contactName: _contactName ?? '',
        date: _date,
        total: 0, // recalculé côté repo
        itemCount: 0,
        tax: _taxValue,
        status: _status,
        paymentMethod: _paymentMethod,
        notes: _notes.text.trim(),
        createdAt: DateTime.now(),
      );
      await ref.read(transactionsRepositoryProvider).create(
            header: header,
            lines: validLines.map((l) => l.toModel()).toList(),
          );
      if (!mounted) return;
      _toast('$_title enregistrée');
      context.go(_basePath);
    } catch (e) {
      if (!mounted) return;
      _showError('Erreur : $e');
      debugPrint('=== Error saving transaction: $e ===');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  void _showError(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialized();
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;
    final contacts = ref.watch(contactsProvider(_contactKind));
    final products = ref.watch(productsProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        AppSpacing.s24,
        sidePadding,
        AppSpacing.s32,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'Nouvelle ${_title.toLowerCase()}',
              breadcrumbs: [
                'Tableau de bord',
                _listLabel,
                'Nouvelle',
              ],
              showBack: true,
              actions: [
                PrimaryButton(
                  label: 'Annuler',
                  onPressed: () => context.go(_basePath),
                  variant: PrimaryButtonVariant.outlined,
                ),
                PrimaryButton(
                  label: 'Enregistrer',
                  icon: Icons.check,
                  loading: _submitting,
                  onPressed: _save,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            AppCard(
              title: 'Informations',
              child: _TwoCol(
                a: _ReferenceDisplay(
                  reference: _reference.text,
                  onRegenerate: () => setState(() {
                    _reference.text = ref
                        .read(transactionsRepositoryProvider)
                        .generateReference(widget.kind);
                  }),
                ),
                b: _ContactPicker(
                  contacts: contacts,
                  value: _contactId,
                  kindLabel: _isPurchase ? 'Fournisseur' : 'Client',
                  kindLabelPlural:
                      _isPurchase ? 'fournisseurs' : 'clients',
                  onChanged: (c) => setState(() {
                    _contactId = c?.id;
                    _contactName = c?.name;
                  }),
                  onAddNew: () => context.push(
                    _isPurchase
                        ? '/suppliers/new'
                        : '/customers/new',
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Lignes de la ${_title.toLowerCase()}',
              trailing: TextButton.icon(
                onPressed: () =>
                    setState(() => _lines.add(_LineDraft())),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter une ligne'),
              ),
              child: _LinesEditor(
                lines: _lines,
                products: products,
                useCost: _isPurchase,
                onChanged: () => setState(() {}),
                onRemove: (i) => setState(() => _lines.removeAt(i)),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Paramètres',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TwoCol(
                    a: _DateField(
                      label: 'Date *',
                      value: _date,
                      onTap: _pickDate,
                    ),
                    b: _DropdownField<TransactionStatus>(
                      label: 'Statut',
                      value: _status,
                      items: [
                        for (final s in TransactionStatus.forKind(widget.kind))
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (v) =>
                          setState(() => _status = v ?? _status),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _TwoCol(
                    a: _DropdownField<String>(
                      label: 'Mode de paiement',
                      value: _paymentMethod,
                      items: [
                        for (final m in _paymentMethods)
                          DropdownMenuItem(value: m, child: Text(m)),
                      ],
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v ?? _paymentMethod),
                    ),
                    b: AppTextField(
                      label: 'TVA / Taxe',
                      hintText: '0',
                      controller: _tax,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.euro,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    label: 'Notes',
                    hintText: 'Commentaires…',
                    controller: _notes,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            _TotalsCard(
              subtotal: _subtotal,
              tax: _taxValue,
              total: _total,
              itemCount: _itemCount,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────
// Éditeur de lignes
// ──────────────────────────────────────────────────────────────────────

class _LinesEditor extends StatelessWidget {
  const _LinesEditor({
    required this.lines,
    required this.products,
    required this.useCost,
    required this.onChanged,
    required this.onRemove,
  });

  final List<_LineDraft> lines;
  final List<Product> products;
  final bool useCost; // achat → prix d'achat ; sinon prix de vente
  final VoidCallback onChanged;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Row(
          children: const [
            Icon(Icons.info_outline, color: AppColors.textMuted, size: 18),
            SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                'Ajoutez au moins un produit avant de créer une transaction.',
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: _LineRow(
              key: ValueKey('line-$i'),
              line: lines[i],
              products: products,
              useCost: useCost,
              canRemove: lines.length > 1,
              onRemove: () => onRemove(i),
              onChanged: onChanged,
            ),
          ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    super.key,
    required this.line,
    required this.products,
    required this.useCost,
    required this.canRemove,
    required this.onRemove,
    required this.onChanged,
  });

  final _LineDraft line;
  final List<Product> products;
  final bool useCost;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);
    final productPicker = _ProductPicker(
      products: products,
      value: line.productId,
      onChanged: (p) {
        line.productId = p?.id;
        line.productName = p?.name ?? '';
        line.unitPrice = p != null ? (useCost ? p.cost : p.price) : 0;
        onChanged();
      },
    );

    final qty = SizedBox(
      width: 90,
      child: TextFormField(
        initialValue: line.quantity.toString(),
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Qté'),
        onChanged: (v) {
          line.quantity = int.tryParse(v) ?? 0;
          onChanged();
        },
      ),
    );

    final price = SizedBox(
      width: 140,
      child: TextFormField(
        initialValue: line.unitPrice.toStringAsFixed(2),
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Prix U.'),
        onChanged: (v) {
          line.unitPrice = double.tryParse(v.replaceAll(',', '.')) ?? 0;
          onChanged();
        },
      ),
    );

    final subtotal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sous-total', style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        Text(
          AppFormatters.currency(line.subtotal),
          style: AppTextStyles.subtitle,
        ),
      ],
    );

    final remove = IconButton(
      icon: const Icon(Icons.delete_outline,
          color: AppColors.danger, size: 20),
      tooltip: 'Retirer la ligne',
      onPressed: canRemove ? onRemove : null,
    );

    if (isMobile) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.r8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            productPicker,
            const SizedBox(height: AppSpacing.s12),
            Row(children: [qty, const SizedBox(width: 12), price]),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Expanded(child: subtotal),
                remove,
              ],
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: productPicker),
        const SizedBox(width: AppSpacing.s12),
        qty,
        const SizedBox(width: AppSpacing.s12),
        price,
        const SizedBox(width: AppSpacing.s12),
        SizedBox(width: 110, child: subtotal),
        remove,
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────
// Widgets utilitaires (contact picker, product picker, date, dropdown)
// ──────────────────────────────────────────────────────────────────────

class _ProductPicker extends StatelessWidget {
  const _ProductPicker({
    required this.products,
    required this.value,
    required this.onChanged,
  });
  final List<Product> products;
  final String? value;
  final ValueChanged<Product?> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = products.any((p) => p.id == value) ? value : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Produit *', style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<String?>(
          initialValue: safeValue,
          isExpanded: true,
          decoration: const InputDecoration(),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: AppTextStyles.subtitle.copyWith(color: AppColors.textPrimary),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('— Choisir un produit —'),
            ),
            for (final p in products)
              DropdownMenuItem<String?>(
                value: p.id,
                child: Text(
                  '${p.name}  ·  ${AppFormatters.currency(p.price)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) {
            final p = id == null
                ? null
                : products.firstWhere((x) => x.id == id);
            onChanged(p);
          },
        ),
      ],
    );
  }
}

/// Affichage en lecture seule de la référence auto-générée, avec bouton
/// pour régénérer. On ne laisse pas l'utilisateur la modifier à la main
/// pour éviter les doublons accidentels.
class _ReferenceDisplay extends StatelessWidget {
  const _ReferenceDisplay({
    required this.reference,
    required this.onRegenerate,
  });

  final String reference;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Référence', style: AppTextStyles.label),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppRadius.r6),
              ),
              child: Text(
                'auto',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.r8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.tag, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reference,
                  style: AppTextStyles.subtitle.copyWith(
                    fontFamily: 'monospace',
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: 'Régénérer',
                onPressed: onRegenerate,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          'Générée automatiquement — appuyez sur ↻ pour en créer une autre.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}

/// Picker de contact avec recherche (tape le nom / email / entreprise)
/// et bouton « + Nouveau » qui ouvre le formulaire de création.
class _ContactPicker extends StatefulWidget {
  const _ContactPicker({
    required this.contacts,
    required this.value,
    required this.kindLabel,
    required this.kindLabelPlural,
    required this.onChanged,
    required this.onAddNew,
  });

  final List<Contact> contacts;
  final String? value;
  final String kindLabel;
  final String kindLabelPlural;
  final ValueChanged<Contact?> onChanged;
  final VoidCallback onAddNew;

  @override
  State<_ContactPicker> createState() => _ContactPickerState();
}

class _ContactPickerState extends State<_ContactPicker> {
  Contact? get _selected {
    if (widget.value == null) return null;
    try {
      return widget.contacts.firstWhere((c) => c.id == widget.value);
    } catch (_) {
      return null;
    }
  }

  Future<void> _openPicker() async {
    final picked = await showDialog<Contact>(
      context: context,
      builder: (_) => _ContactSearchDialog(
        contacts: widget.contacts,
        kindLabel: widget.kindLabel,
        kindLabelPlural: widget.kindLabelPlural,
      ),
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('${widget.kindLabel} *', style: AppTextStyles.label),
            const Spacer(),
            TextButton.icon(
              onPressed: widget.onAddNew,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
              label: Text('Nouveau ${widget.kindLabel.toLowerCase()}'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        InkWell(
          onTap: widget.contacts.isEmpty ? null : _openPicker,
          borderRadius: BorderRadius.circular(AppRadius.r8),
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.person_outline, size: 20),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              hintText: widget.contacts.isEmpty
                  ? 'Aucun ${widget.kindLabel.toLowerCase()} — cliquez sur « Nouveau »'
                  : 'Sélectionner un ${widget.kindLabel.toLowerCase()}…',
              errorText: null,
            ),
            child: selected == null
                ? Text(
                    widget.contacts.isEmpty
                        ? 'Aucun ${widget.kindLabel.toLowerCase()}'
                        : 'Cliquez pour choisir',
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.textMuted),
                  )
                : Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.infoSurface,
                        child: Text(
                          selected.initials,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.info,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(selected.name,
                                style: AppTextStyles.subtitle),
                            if (selected.company.isNotEmpty)
                              Text(
                                selected.company,
                                style: AppTextStyles.caption,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: 'Retirer',
                        onPressed: () => widget.onChanged(null),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
          ),
        ),
        if (selected == null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s4),
            child: Text(
              '${widget.kindLabel} requis',
              style: AppTextStyles.caption.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}

/// Dialog de recherche dans la liste des contacts.
class _ContactSearchDialog extends StatefulWidget {
  const _ContactSearchDialog({
    required this.contacts,
    required this.kindLabel,
    required this.kindLabelPlural,
  });

  final List<Contact> contacts;
  final String kindLabel;
  final String kindLabelPlural;

  @override
  State<_ContactSearchDialog> createState() => _ContactSearchDialogState();
}

class _ContactSearchDialogState extends State<_ContactSearchDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final filtered = q.isEmpty
        ? widget.contacts
        : widget.contacts.where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q) ||
            c.company.toLowerCase().contains(q)).toList();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('Choisir un ${widget.kindLabel.toLowerCase()}',
                      style: AppTextStyles.h4),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText:
                      'Rechercher parmi ${widget.contacts.length} ${widget.kindLabelPlural}…',
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Flexible(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s24),
                          child: Text(
                            'Aucun résultat.',
                            style: AppTextStyles.body,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final c = filtered[i];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.infoSurface,
                              child: Text(
                                c.initials,
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.info,
                                ),
                              ),
                            ),
                            title: Text(c.name,
                                style: AppTextStyles.subtitle),
                            subtitle: Text(
                              [
                                if (c.company.isNotEmpty) c.company,
                                if (c.email.isNotEmpty) c.email,
                              ].join(' · '),
                            ),
                            onTap: () => Navigator.of(context).pop(c),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.itemCount,
  });
  final double subtotal;
  final double tax;
  final double total;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      title: 'Totaux',
      child: Column(
        children: [
          _row('Articles',
              '${AppFormatters.number(itemCount)} unité${itemCount > 1 ? "s" : ""}'),
          _row('Sous-total', AppFormatters.currency(subtotal)),
          _row('Taxe', AppFormatters.currency(tax)),
          const Divider(height: AppSpacing.s24),
          Row(
            children: [
              Expanded(child: Text('Total', style: AppTextStyles.h3)),
              Text(
                AppFormatters.currency(total),
                style: AppTextStyles.h3.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(value, style: AppTextStyles.subtitle),
        ],
      ),
    );
  }
}

class _TwoCol extends StatelessWidget {
  const _TwoCol({required this.a, required this.b});
  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobile(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [a, const SizedBox(height: AppSpacing.s16), b],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: AppSpacing.s16),
        Expanded(child: b),
      ],
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<T>(
          initialValue: value,
          decoration: const InputDecoration(),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: AppTextStyles.subtitle
              .copyWith(color: AppColors.textPrimary),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField(
      {required this.label, required this.value, required this.onTap});
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.r8),
          child: InputDecorator(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
            ),
            child: Text(AppFormatters.shortDate(value),
                style: AppTextStyles.subtitle),
          ),
        ),
      ],
    );
  }
}
