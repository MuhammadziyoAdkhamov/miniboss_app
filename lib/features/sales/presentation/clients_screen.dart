import '../../../routing/menu.dart';
import '../../../core/widgets/ios_kit.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/phone.dart';
import '../../../core/format/phone_input.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../domain/sale.dart';
import '../sales_strings.dart';
import 'sale_widgets.dart';

/// Mijozlar (TZ 6.9): ism, telefon; bosilsa — mijozning sotuvlari.
class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  String _q = '';

  Future<void> _open([Client? c]) async {
    final saved = await Navigator.of(context).push<Client>(
      MaterialPageRoute(builder: (_) => ClientFormScreen(client: c)),
    );
    if (saved != null) invalidateLists(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final readOnly = ref.watch(readOnlyProvider(AppSection.clients));
    return SectionScaffold(
      section: AppSection.clients,
      title: l.sectionClients,
      showFilialPicker: false,
      fab: FloatingActionButton.extended(
        onPressed: () => _open(),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l.commonAdd),
      ),
      body: Column(
        children: [
          SearchBarRow(onChanged: (v) => setState(() => _q = v)),
          Expanded(
            child: QueryList<Client>(
              query: PagedQuery('/clients', {'q': _q}, Client.fromJson),
              empty: EmptyState(
                text: SalesStrings.clientsEmpty,
                icon: Icons.people_outline,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              itemBuilder: (context, c) => ClientTile(
                client: c,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ClientSalesScreen(client: c),
                  ),
                ),
                onLongPress: readOnly
                    ? null
                    : () => showActionsSheet(
                        context,
                        title: c.fullName,
                        actions: [
                          LongPressAction(
                            label: l.commonEdit,
                            icon: Icons.edit_outlined,
                            onTap: () => _open(c),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ClientTile extends StatelessWidget {
  const ClientTile({
    super.key,
    required this.client,
    this.onTap,
    this.onLongPress,
    this.selected = false,
  });

  final Client client;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = client;
    final sub = [
      if ((c.phone ?? '').isNotEmpty) formatPhone(c.phone),
      if ((c.note ?? '').isNotEmpty) c.note!,
    ].join(' · ');
    return GroupRow(
      icon: selected ? CupertinoIcons.check_mark : CupertinoIcons.person_fill,
      iconColor: selected
          ? Theme.of(context).colorScheme.primary
          : sectionColor(AppSection.clients),
      title: c.fullName,
      subtitle: sub.isEmpty ? null : sub,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// Bitta mijozning sotuvlari.
class ClientSalesScreen extends ConsumerWidget {
  const ClientSalesScreen({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(client.fullName)),
      body: SalesList(
        params: {'client_id': client.id},
        canCancel: canCancelSales(ref),
        empty: const EmptyState(
          text: SalesStrings.clientSalesEmpty,
          icon: Icons.receipt_long_outlined,
        ),
      ),
    );
  }
}

/// Mijoz qo'shish/tahrirlash. Saqlangach `Client` qaytaradi.
class ClientFormScreen extends ConsumerStatefulWidget {
  const ClientFormScreen({super.key, this.client});

  final Client? client;

  @override
  ConsumerState<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends ConsumerState<ClientFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.client?.fullName);
  late final _phone = TextEditingController(
    text: phoneFieldText(widget.client?.phone),
  );
  late final _note = TextEditingController(text: widget.client?.note);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(clientsRepositoryProvider);
    final phone = phoneForApi(_phone.text);
    final note = _note.text.trim();
    final body = {
      'full_name': _name.text.trim(),
      'phone': phone.isEmpty ? null : phone,
      'note': note.isEmpty ? null : note,
    };
    Client? result;
    final ok = await runSave((key) async {
      result = widget.client == null
          ? await repo.create(body, key)
          : await repo.update(widget.client!.id, body);
    });
    if (ok && mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: widget.client == null
          ? SalesStrings.clientNew
          : SalesStrings.clientEdit,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        AppTextField(
          controller: _name,
          label: SalesStrings.clientName,
          required: true,
          autofocus: widget.client == null,
          serverError: err('full_name'),
        ),
        AppTextField(
          controller: _phone,
          label: SalesStrings.phone,
          keyboardType: TextInputType.phone,
          inputFormatters: const [UzPhoneFormatter()],
          serverError: err('phone'),
          validator: (v) =>
              phoneLocalDigits(v ?? '').isEmpty || isPhoneComplete(v ?? '')
              ? null
              : "Raqam to'liq emas: +998 90 123 45 67",
        ),
        AppTextField(
          controller: _note,
          label: SalesStrings.note,
          maxLines: 3,
          serverError: err('note'),
        ),
      ],
    );
  }
}
