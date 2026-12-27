import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

String money(int value) {
  final digits = value.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
    out.write(digits[i]);
  }
  return '$out F';
}

String orderCode(int id) => '#FO${id.toString().padLeft(5, '0')}';

String statusLabel(String status) => const {
      'PENDING': 'En attente',
      'CONFIRMED': 'Confirmée',
      'PREPARING': 'En préparation',
      'READY': 'Prête',
      'PICKED_UP': 'Récupérée',
      'OUT_FOR_DELIVERY': 'En livraison',
      'DELIVERED': 'Déjà livrée',
      'CANCELLED': 'Annulée',
    }[status] ??
    status;

void toast(BuildContext context, Object message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$message')));
}

/// Image exportée de Figma, avec une icône tant que le fichier est absent.
class FigmaAsset extends StatelessWidget {
  const FigmaAsset(this.name, {super.key, required this.icon, this.size = 28, this.color});

  final String name;
  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/$name.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(icon, size: size, color: color ?? AppColors.primary),
      );
}

/// Photo fournie par l'API.
class ApiImage extends StatelessWidget {
  const ApiImage(this.url, {super.key, required this.width, required this.height});

  final String? url;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final full = AppScope.of(context).client.resolveImage(url);
    final empty = Container(
      width: width,
      height: height,
      color: AppColors.surface,
      child: const Icon(Icons.restaurant, color: AppColors.muted),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: full == null
          ? empty
          : Image.network(full,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => empty),
    );
  }
}

class Message extends StatelessWidget {
  const Message(this.text, {super.key, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Réessayer')),
          ]),
        ),
      );
}

/// Charge des données avec états d'attente, d'erreur et « tirer pour actualiser ».
class Loader<T> extends StatefulWidget {
  const Loader({super.key, required this.load, required this.builder, this.refreshOn});

  final Future<T> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function()) builder;
  final Stream<Object?>? refreshOn;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  T? _data;
  Object? _error;
  int _request = 0;
  late final _subscription = widget.refreshOn?.listen((_) => _reload());

  @override
  void initState() {
    super.initState();
    _subscription;
    _reload();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final request = ++_request;
    try {
      final data = await widget.load();
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() => _error = e);
      if (_data != null) toast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return RefreshIndicator(
        onRefresh: _reload,
        // Aussi pour les listes placées dans des onglets.
        notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
        child: widget.builder(context, data, _reload),
      );
    }
    if (_error != null) {
      return Message('$_error', onRetry: () {
        setState(() => _error = null);
        _reload();
      });
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Bouton qui se désactive pendant l'appel et affiche l'erreur de l'API.
class SubmitButton extends StatefulWidget {
  const SubmitButton(this.label, this.onPressed, {super.key});

  final String label;
  final Future<void> Function()? onPressed;

  @override
  State<SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<SubmitButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed?.call();
    } catch (e) {
      if (mounted) toast(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: _busy || widget.onPressed == null ? null : _run,
        child: _busy
            ? const SizedBox(
                width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(widget.label),
      );
}
