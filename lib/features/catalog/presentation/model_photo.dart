import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../core/theme/tokens.dart';

/// Server qabul qiladigan eng katta rasm (5 MB).
const _maxBytes = 5 * 1024 * 1024;

/// `/rasmlar/...` faqat token bilan beriladi — rasm ilovaning dio'si orqali olinadi.
/// Fayl nomi o'zgarmas: kelgan rasm keshda qoladi, xato bo'lsa keyingi safar qayta so'raladi.
final _photoBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, url) async {
      final dio = ref.watch(dioProvider);
      final link = ref.keepAlive();
      try {
        final r = await apiCall(
          () => dio.get<List<int>>(
            url,
            options: Options(responseType: ResponseType.bytes),
          ),
        );
        return Uint8List.fromList(r.data ?? const []);
      } catch (_) {
        link.close();
        rethrow;
      }
    });

/// Model rasmi (bichuv markeri). Bosilsa — butun ekranda kattalashtirib ko'riladi.
/// [editable] bo'lsa: rasm yo'q — katta "Расм қўшиш" maydoni, bor — "Расмни алмаштириш".
class ModelPhoto extends ConsumerWidget {
  const ModelPhoto({
    super.key,
    required this.modelId,
    this.height = 160,
    this.editable = false,
  });
  final int modelId;
  final double height;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (photo, full) = ref.watch(
      catalogProvider.select((c) {
        final m = c.value?.models.where((m) => m.id == modelId).firstOrNull;
        return (m?.photo, m?.photoFull);
      }),
    );
    final image = photo == null
        ? null
        : GestureDetector(
            onTap: () => _showFull(context, full ?? photo),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: ColoredBox(
                  color: context.appPalette.fill,
                  child: _PhotoImage(photo, fit: BoxFit.cover),
                ),
              ),
            ),
          );
    if (!editable) return image ?? const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (image != null) ...[image, const SizedBox(height: AppSpace.md)],
        _PickButton(
          modelId: modelId,
          placeholderHeight: image == null ? height : null,
        ),
      ],
    );
  }
}

/// Bichuv marker (chizma) rasmi. Serverda `marker_rasm` = `markerlar/NOM`:
/// kichigi `/rasmlar/NOM_kichik.webp`, kattasi `/rasmlar/NOM.webp`;
/// demo'da — fayl yo'li. Bosilsa butun ekranda kattalashtiriladi.
class MarkerPhoto extends ConsumerWidget {
  const MarkerPhoto({super.key, required this.marker, this.height = 120});
  final String marker;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiModeProvider);
    final small = api ? '/rasmlar/${marker}_kichik.webp' : marker;
    final full = api ? '/rasmlar/$marker.webp' : marker;
    return GestureDetector(
      onTap: () => _showFull(context, full),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: ColoredBox(
            color: context.appPalette.fill,
            child: _PhotoImage(small, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

/// Hali yuborilmagan, telefondan tanlangan rasm (oldindan ko'rish).
class PickedPhoto extends StatelessWidget {
  const PickedPhoto(this.path, {super.key, this.height = 120});
  final String path;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: kIsWeb
          ? Image.network(path, fit: BoxFit.cover)
          : Image.file(File(path), fit: BoxFit.cover),
    ),
  );
}

/// Bichuv marker rasmini butun ekranda ochadi.
Future<void> showMarkerFull(BuildContext context, WidgetRef ref, String m) =>
    _showFull(context, ref.read(apiModeProvider) ? '/rasmlar/$m.webp' : m);

/// Demo'da — telefondagi fayl, serverda — token bilan olingan rasm.
class _PhotoImage extends ConsumerWidget {
  const _PhotoImage(this.src, {required this.fit});
  final String src;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final broken = Center(
      child: Icon(
        CupertinoIcons.photo,
        size: 36,
        color: context.appPalette.muted,
      ),
    );
    Widget onError(BuildContext _, Object _, StackTrace? _) => broken;
    if (!ref.watch(apiModeProvider)) {
      return kIsWeb
          ? Image.network(src, fit: fit, errorBuilder: onError)
          : Image.file(File(src), fit: fit, errorBuilder: onError);
    }
    final bytes = ref.watch(_photoBytesProvider(src));
    final data = bytes.value;
    if (data != null) {
      return Image.memory(
        data,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: onError,
      );
    }
    if (bytes.hasError) return broken;
    return const Center(child: CupertinoActivityIndicator());
  }
}

/// Butun ekranda, barmoq bilan kattalashtirib ko'rish.
Future<void> _showFull(BuildContext context, String src) => showDialog<void>(
  context: context,
  builder: (ctx) => Dialog.fullscreen(
    backgroundColor: Colors.black,
    child: Stack(
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            maxScale: 6,
            child: _PhotoImage(src, fit: BoxFit.contain),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.sm),
              child: IconButton.filled(
                tooltip: ctx.l10n.close,
                iconSize: 30,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(CupertinoIcons.xmark),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);

/// Kamera yoki galereyadan rasm tanlaydi; fayl yo'lini qaytaradi (bekor qilinsa yoki katta bo'lsa null).
Future<String?> pickModelPhotoPath(BuildContext context) async {
  final l = context.l10n;
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg,
        ),
        child: GroupSection(
          children: [
            GroupRow(
              title: l.takePhoto,
              icon: CupertinoIcons.camera,
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            GroupRow(
              title: l.fromGallery,
              icon: CupertinoIcons.photo,
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    ),
  );
  if (source == null || !context.mounted) return null;
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1600,
    imageQuality: 80,
  );
  if (file == null || !context.mounted) return null;
  if (await file.length() > _maxBytes) {
    if (context.mounted) context.toast(l.photoTooBig);
    return null;
  }
  return file.path;
}

/// Yangi model qo'shishda: rasm hali serverga yuborilmaydi, yo'li [onPicked] orqali beriladi.
class NewModelPhotoPicker extends StatelessWidget {
  const NewModelPhotoPicker({
    super.key,
    required this.path,
    required this.onPicked,
  });
  final String? path;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    Future<void> pick() async {
      final picked = await pickModelPhotoPath(context);
      if (picked != null) onPicked(picked);
    }

    if (path != null) {
      // PickedPhoto web'da (blob URL) ham, telefonda (fayl) ham ko'rsatadi.
      return GestureDetector(
        onTap: pick,
        child: PickedPhoto(path!, height: 160),
      );
    }
    return Material(
      color: p.fill,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: pick,
        child: SizedBox(
          height: 100,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.camera, size: 36, color: p.muted),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.addPhoto,
                style: TextStyle(
                  fontSize: AppFont.bodyLarge,
                  fontWeight: FontWeight.w600,
                  color: p.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickButton extends ConsumerStatefulWidget {
  const _PickButton({required this.modelId, this.placeholderHeight});
  final int modelId;

  /// Berilsa — rasm yo'q: katta "Расм қўшиш" maydoni; aks holda "Расмни алмаштириш" tugmasi.
  final double? placeholderHeight;

  @override
  ConsumerState<_PickButton> createState() => _PickButtonState();
}

class _PickButtonState extends ConsumerState<_PickButton> {
  bool _busy = false;

  Future<void> _pick() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final path = await pickModelPhotoPath(context);
      if (path == null || !mounted) return;
      await ref
          .read(catalogRepositoryProvider)
          .setModelPhoto(widget.modelId, path);
      if (!mounted) return;
      context.toast(l.photoSaved);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final height = widget.placeholderHeight;
    if (height == null) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: _busy ? null : _pick,
        icon: _busy
            ? const CupertinoActivityIndicator()
            : const Icon(CupertinoIcons.camera),
        label: Text(
          l.changePhoto,
          style: const TextStyle(fontSize: AppFont.bodyLarge),
        ),
      );
    }
    return Material(
      color: p.fill,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: _busy ? null : _pick,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: _busy
              ? const Center(child: CupertinoActivityIndicator(radius: 14))
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.md),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.camera, size: 40, color: p.muted),
                        const SizedBox(height: AppSpace.sm),
                        Text(
                          l.addPhoto,
                          style: TextStyle(
                            fontSize: AppFont.bodyLarge,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
