import 'package:flutter/material.dart';
import 'package:tokokita/bloc/produk_bloc.dart';
import 'package:tokokita/model/produk.dart';
import 'package:tokokita/widget/success_dialog.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class ProdukForm extends StatefulWidget {
  final Produk? produk;

  const ProdukForm({super.key, this.produk});

  @override
  State<ProdukForm> createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();

  bool get _isUpdate => widget.produk != null;

  @override
  void initState() {
    super.initState();

    if (_isUpdate) {
      _kodeController.text = widget.produk!.kodeProduk ?? '';
      _namaController.text = widget.produk!.namaProduk ?? '';
      _hargaController.text = widget.produk!.hargaProduk?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final judul = _isUpdate ? 'UBAH PRODUK' : 'TAMBAH PRODUK';

    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _kodeProdukTextField(),
              _namaProdukTextField(),
              _hargaProdukTextField(),
              const SizedBox(height: 20),
              _buttonSubmit(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kodeProdukTextField() {
    return TextFormField(
      controller: _kodeController,
      decoration: const InputDecoration(labelText: 'Kode Produk'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Kode Produk harus diisi';
        }
        return null;
      },
    );
  }

  Widget _namaProdukTextField() {
    return TextFormField(
      controller: _namaController,
      decoration: const InputDecoration(labelText: 'Nama Produk'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Nama Produk harus diisi';
        }
        return null;
      },
    );
  }

  Widget _hargaProdukTextField() {
    return TextFormField(
      controller: _hargaController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Harga'),
      validator: (value) {
        if (value == null || int.tryParse(value) == null) {
          return 'Harga harus berupa angka';
        }
        if (int.parse(value) <= 0) {
          return 'Harga harus lebih dari 0';
        }
        return null;
      },
    );
  }

  Widget _buttonSubmit() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      child: _isLoading
          ? const CircularProgressIndicator()
          : Text(_isUpdate ? 'UBAH' : 'SIMPAN'),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final produk = Produk(
      id: widget.produk?.id,
      kodeProduk: _kodeController.text.trim(),
      namaProduk: _namaController.text.trim(),
      hargaProduk: int.parse(_hargaController.text),
    );

    try {
      final success = _isUpdate
          ? await ProdukBloc.updateProduk(produk: produk)
          : await ProdukBloc.addProduk(produk: produk);

      if (!success) {
        throw Exception('Server tidak mengonfirmasi penyimpanan data');
      }

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => SuccessDialog(
          description: _isUpdate
              ? 'Data produk berhasil diubah'
              : 'Data produk berhasil disimpan',
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Gagal menyimpan produk: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
