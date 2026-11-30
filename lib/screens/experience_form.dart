import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/app_routes.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/form_validation.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/form_summary_row.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({this.popOnSuccess = false, super.key});

  /// When true, the page pops with `true` after a successful save so the
  /// caller (the experience list) can refresh itself. Otherwise it replaces
  /// itself with a freshly loaded [ExperienceListScreen].
  final bool popOnSuccess;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _organizationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _organizationController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final initialDate = isStartDate
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? _startDate ?? DateTime.now());

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startDate = selectedDate;
        _startDateController.text = formatPortfolioDate(selectedDate);
      } else {
        _endDate = selectedDate;
        _endDateController.text = formatPortfolioDate(selectedDate);
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) return;

    final newExperience = Experience(
      title: _titleController.text.trim(),
      organization: _organizationController.text.trim(),
      description: _descriptionController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      imageUrl: _imageUrlController.text.trim(),
    );

    final apiClient = context.read<ApiClient>();
    setState(() => _isSubmitting = true);
    final Experience created;
    try {
      created = await apiClient.createExperience(newExperience, token: token);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (e.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesi berakhir. Silakan login ulang.')),
        );
        await ensureLoggedIn(context);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pengalaman (${e.statusCode}).'),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    await _showSuccessDialog(created);
    if (!mounted) return;
    if (widget.popOnSuccess) {
      Navigator.pop(context, true);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(name: AppRoutes.experienceList),
          builder: (_) => const ExperienceListScreen(),
        ),
      );
    }
  }

  Future<void> _showSuccessDialog(Experience created) {
    final startDate = created.startDate;
    final endDate = created.endDate;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pengalaman berhasil disimpan!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormSummaryRow(label: 'Judul', value: created.title),
              FormSummaryRow(label: 'Organisasi', value: created.organization),
              FormSummaryRow(label: 'Deskripsi', value: created.description),
              FormSummaryRow(
                label: 'Tanggal mulai',
                value: startDate == null
                    ? '-'
                    : formatPortfolioDate(startDate.toLocal()),
              ),
              FormSummaryRow(
                label: 'Tanggal selesai',
                value: endDate == null
                    ? 'Masih berlangsung'
                    : formatPortfolioDate(endDate.toLocal()),
              ),
              FormSummaryRow(
                label: 'URL gambar',
                value: created.imageUrl.isEmpty ? '-' : created.imageUrl,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      border: const OutlineInputBorder(),
      alignLabelWithHint: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pengalaman')),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Pengalaman Baru',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lengkapi detail pengalaman sesuai data portofolio web.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: const ValueKey('experience-title'),
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      maxLength: 255,
                      decoration: _inputDecoration(
                        label: 'Judul Pengalaman',
                        hint: 'Contoh: Data Scientist Intern',
                      ),
                      validator: (value) => validateRequiredText(
                        value,
                        fieldName: 'Judul pengalaman',
                        maxLength: 255,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('experience-organization'),
                      controller: _organizationController,
                      textInputAction: TextInputAction.next,
                      maxLength: 255,
                      decoration: _inputDecoration(
                        label: 'Organisasi',
                        hint: 'Contoh: Google',
                      ),
                      validator: (value) => validateRequiredText(
                        value,
                        fieldName: 'Organisasi',
                        maxLength: 255,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('experience-description'),
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      decoration: _inputDecoration(
                        label: 'Deskripsi',
                        hint: 'Jelaskan tanggung jawab dan pencapaianmu.',
                      ),
                      validator: (value) =>
                          validateRequiredText(value, fieldName: 'Deskripsi'),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey('experience-start-date'),
                      controller: _startDateController,
                      readOnly: true,
                      onTap: () => _selectDate(isStartDate: true),
                      decoration: _inputDecoration(
                        label: 'Tanggal Mulai',
                        hint: 'Pilih tanggal',
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      validator: (_) => _startDate == null
                          ? 'Tanggal mulai harus dipilih.'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey('experience-end-date'),
                      controller: _endDateController,
                      readOnly: true,
                      onTap: () => _selectDate(isStartDate: false),
                      decoration: _inputDecoration(
                        label: 'Tanggal Selesai (opsional)',
                        hint: 'Kosongkan jika masih berlangsung',
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      validator: (_) => validateDateOrder(_startDate, _endDate),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey('experience-image-url'),
                      controller: _imageUrlController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      decoration: _inputDecoration(
                        label: 'URL Gambar (opsional)',
                        hint: 'https://example.com/image.jpg',
                      ),
                      validator: validateOptionalHttpUrl,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const ValueKey('experience-save'),
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
