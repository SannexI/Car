import 'package:flutter/material.dart';

import '../../domain/entities/diagnostic_attachment.dart';

class DiagnosticAttachmentTile extends StatelessWidget {
  final DiagnosticAttachment attachment;
  final VoidCallback onOpenTap;
  final VoidCallback onDeleteTap;

  const DiagnosticAttachmentTile({
    super.key,
    required this.attachment,
    required this.onOpenTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPdf = attachment.type == 'pdf';
    final icon = isPdf ? Icons.picture_as_pdf : Icons.image_outlined;
    final color = isPdf ? const Color(0xFFFF5252) : const Color(0xFF20C997);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onOpenTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    attachment.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isPdf ? 'PDF-файл прикреплён' : 'Изображение прикреплено',
                    style: const TextStyle(
                      color: Color(0xFF20C997),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onOpenTap,
              icon: const Icon(
                Icons.open_in_new,
                color: Colors.white54,
              ),
            ),
            IconButton(
              onPressed: onDeleteTap,
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}