import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/utils/form_validation.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final startDate = experience.startDate;
    final endDate = experience.endDate;

    Widget field(String label, String value) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.labelLarge),
            const SizedBox(height: 4),
            SelectableText(value.isEmpty ? '-' : value),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (experience.imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  experience.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image_outlined, size: 48),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(experience.title, style: textTheme.headlineSmall),
            const SizedBox(height: 16),
            field('Organisasi', experience.organization),
            field('Deskripsi', experience.description),
            field(
              'Tanggal mulai',
              startDate == null ? '' : formatPortfolioDate(startDate.toLocal()),
            ),
            field(
              'Tanggal selesai',
              endDate == null
                  ? 'Masih berlangsung'
                  : formatPortfolioDate(endDate.toLocal()),
            ),
            field('URL gambar', experience.imageUrl),
            field('Jumlah love', '${experience.loveCount}'),
            field('Kamu menyukai ini', experience.isLoved ? 'Ya' : 'Tidak'),
            field('Disukai oleh', experience.lovedByNames),
          ],
        ),
      ),
    );
  }
}
