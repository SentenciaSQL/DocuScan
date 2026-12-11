import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:material_ui/material_ui.dart';

enum LegalKind { privacy, terms }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final isPrivacy = kind == LegalKind.privacy;
    return Scaffold(
      appBar: AppBar(
        title: Text(isPrivacy ? 'Privacy policy' : 'Terms and conditions'),
      ),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPrivacy ? _privacy : _terms,
              style: context.texts.bodyMedium?.copyWith(height: 1.55),
            ),
          ],
        ),
      ),
    );
  }
}

const _privacy =
    '''
${AppInfo.name} is built to keep your documents private.

• Scans, PDFs, thumbnails, and recognized text are stored locally on this device.
• DocuScan does not upload documents to a server in this version.
• Camera, photos, and file access are requested only when you start a scan or import.
• Optional analytics and accounts are not included.
• Search and OCR run on the device when the language model is available.
• You can clear temporary files from Settings → Storage.

If a later version adds cloud sync, it will require an explicit opt-in. Contact ${AppInfo.supportEmail} with privacy questions.
''';

const _terms =
    '''
${AppInfo.name} is provided for personal document capture and organization.

• You are responsible for the documents you scan and for having the right to store them.
• The app works offline for scanning, editing, OCR, PDF generation, and library management once language models are on the device.
• Features described as upcoming are not a guarantee of a specific release date.
• Open-source packages are used under their own licenses, available in About → Open-source licenses.

Use ${AppInfo.name} in accordance with local law. These terms may be updated before a public store release.
''';
