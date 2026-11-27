import 'package:flutter/material.dart';
import 'package:tokokita/bloc/produk_bloc.dart';
import 'package:tokokita/model/produk.dart';
import 'package:tokokita/ui/produk_form.dart';
import 'package:tokokita/widget/success_dialog.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class ProdukDetail extends StatefulWidget {
  final Produk produk;

  const ProdukDetail({super.key, required this.produk});

  @override
  State<ProdukDetail> createState() => _ProdukDetailState();
}

class _ProdukDetailState extends State<ProdukDetail> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final produk = widget.produk;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Kode : ${produk.kodeProduk ?? '-'}',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                'Nama : ${produk.namaProduk ?? '-'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Harga : Rp ${produk.hargaProduk ?? 0}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 24),
              _tombolHapusEdit(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombolHapusEdit() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProdukForm(produk: widget.produk),
              ),
            );
            if (mounted) Navigator.pop(context, true);
          },
          child: const Text('EDIT'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: _isDeleting ? null : confirmHapus,
          child: _isDeleting
              ? const CircularProgressIndicator()
              : const Text('DELETE'),
        ),
      ],
    );
  }

  Future<void> confirmHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: const Text('Yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || widget.produk.id == null) return;

    setState(() => _isDeleting = true);

    try {
      final success = await ProdukBloc.deleteProduk(id: widget.produk.id!);
      if (!success) throw Exception('Server tidak mengonfirmasi penghapusan');

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => const SuccessDialog(
          description: 'Data produk berhasil dihapus',
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Gagal menghapus produk: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }
}
