import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../shared/app_colors.dart';
import '../services/announcement_service.dart';

class AnnouncementComposerPage extends StatefulWidget {
  const AnnouncementComposerPage({required this.accessToken, super.key});

  final String? accessToken;

  @override
  State<AnnouncementComposerPage> createState() =>
      _AnnouncementComposerPageState();
}

class _AnnouncementComposerPageState extends State<AnnouncementComposerPage> {
  final title = TextEditingController();
  final body = TextEditingController();
  final formKey = GlobalKey<FormState>();
  XFile? image;
  Uint8List? imageBytes;
  bool submitting = false;

  AnnouncementService get service =>
      AnnouncementService(accessToken: widget.accessToken ?? '');

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final selected = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (selected == null) return;
    final bytes = await selected.readAsBytes();
    if (mounted)
      setState(() {
        image = selected;
        imageBytes = bytes;
      });
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => submitting = true);
    try {
      final imageId = image == null ? null : await service.uploadImage(image!);
      await service.create(
        title: title.text.trim(),
        body: body.text.trim(),
        imageFileId: imageId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcement submitted for approval.')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      backgroundColor: deepMaroon,
      foregroundColor: appWhite,
      title: const Text(
        'Post Announcement',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Share an update with MG2021 members.',
            style: TextStyle(color: appDark, fontSize: 13),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: title,
            decoration: const InputDecoration(
              labelText: 'Title',
              prefixIcon: Icon(Icons.title_rounded),
            ),
            validator: (value) => value == null || value.trim().length < 3
                ? 'Enter a title'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: body,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Announcement text',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.notes_rounded),
            ),
            validator: (value) => value == null || value.trim().length < 5
                ? 'Write the announcement'
                : null,
          ),
          const SizedBox(height: 16),
          if (imageBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.memory(imageBytes!, height: 180, fit: BoxFit.cover),
            )
          else
            Container(
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: appWhite,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: softGold),
              ),
              child: const Icon(
                Icons.image_outlined,
                color: burgundy,
                size: 42,
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: submitting ? null : pickImage,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(
              image == null ? 'Upload picture (optional)' : 'Change picture',
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: submitting ? null : submit,
              icon: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: appWhite,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(submitting ? 'Submitting...' : 'Submit for approval'),
            ),
          ),
        ],
      ),
    ),
  );
}
