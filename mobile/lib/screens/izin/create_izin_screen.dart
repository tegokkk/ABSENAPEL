import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../providers/izin_provider.dart';

class CreateIzinScreen extends StatefulWidget {
  const CreateIzinScreen({super.key});

  @override
  State<CreateIzinScreen> createState() => _CreateIzinScreenState();
}

class _CreateIzinScreenState extends State<CreateIzinScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedJenis = 'SAKIT';
  DateTime _tanggalAwal = DateTime.now();
  DateTime _tanggalAkhir = DateTime.now();
  final _keteranganController = TextEditingController();
  File? _lampiranFile;
  String? _lampiranBase64;

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _tanggalAwal : _tanggalAkhir,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _tanggalAwal = picked;
          if (_tanggalAkhir.isBefore(_tanggalAwal)) {
            _tanggalAkhir = _tanggalAwal;
          }
        } else {
          _tanggalAkhir = picked;
        }
      });
    }
  }

  Future<void> _pickAttachment() async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );
      if (photo != null && mounted) {
        final file = File(photo.path);
        final bytes = await file.readAsBytes();
        final base64 = base64Encode(bytes);
        setState(() {
          _lampiranFile = file;
          _lampiranBase64 = 'data:image/jpeg;base64,$base64';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih berkas: $e')),
        );
      }
    }
  }

  void _removeAttachment() {
    setState(() {
      _lampiranFile = null;
      _lampiranBase64 = null;
    });
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<IzinProvider>(context, listen: false);
    final success = await provider.submitIzin(
      tanggalAwal: _tanggalAwal,
      tanggalAkhir: _tanggalAkhir,
      jenisIzin: _selectedJenis,
      keterangan: _keteranganController.text,
      lampiranUrl: _lampiranBase64,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengajuan izin apel berhasil dikirimkan'),
          backgroundColor: AppTheme.accent,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final izinProvider = Provider.of<IzinProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Form Pengajuan Izin Apel'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error banner
                if (izinProvider.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.errorBorder),
                    ),
                    child: Text(
                      izinProvider.errorMessage!,
                      style: const TextStyle(color: AppTheme.error, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 1. Jenis Izin Selector
                const Text(
                  'Kategori Izin',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _jenisChip('SAKIT', Icons.local_hospital_rounded),
                    const SizedBox(width: 8),
                    _jenisChip('IZIN', Icons.event_busy_rounded),
                    const SizedBox(width: 8),
                    _jenisChip('DISPENSASI', Icons.school_rounded),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Date Selection Cards
                const Text(
                  'Periode Izin',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _datePickerCard(
                        label: 'Tanggal Mulai',
                        date: _tanggalAwal,
                        onTap: () => _pickDateRange(true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _datePickerCard(
                        label: 'Tanggal Selesai',
                        date: _tanggalAkhir,
                        onTap: () => _pickDateRange(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Keterangan Field
                const Text(
                  'Alasan / Keterangan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _keteranganController,
                  maxLines: 4,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Jelaskan alasan ketidakhadiran apel secara ringkas dan jelas...',
                    alignLabelWithHint: true,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Keterangan izin wajib diisi';
                    }
                    if (val.trim().length < 5) {
                      return 'Keterangan minimal 5 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 4. Lampiran Bukti
                const Text(
                  'Lampiran Bukti (Opsional)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Foto surat sakit, surat tugas, atau dokumen pendukung',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 8),

                if (_lampiranFile != null) ...[
                  Stack(
                    children: [
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.file(_lampiranFile!, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withOpacity(0.7),
                          radius: 18,
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white),
                            onPressed: _removeAttachment,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  InkWell(
                    onTap: _pickAttachment,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.border, style: BorderStyle.solid),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.add_photo_alternate_outlined, size: 36, color: AppTheme.accent),
                          SizedBox(height: 8),
                          Text('Pilih Foto / Dokumen dari Galeri', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          SizedBox(height: 2),
                          Text('Format JPG / PNG maks 3MB', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 28),

                // Submit Button
                ElevatedButton(
                  onPressed: izinProvider.isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: izinProvider.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.send_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('KIRIM PENGAJUAN IZIN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _jenisChip(String value, IconData icon) {
    final isSelected = _selectedJenis == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedJenis = value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: isSelected ? Colors.white : AppTheme.textSecondary),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _datePickerCard({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    DateUtilsWib.formatShortDate(date),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
