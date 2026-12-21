
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'note_edit_button.dart';

// ======================================================
// KNOW UR RIGHTS - NOTE CARD WIDGET
// ======================================================

class NoteCard extends StatelessWidget {

  final String category;
  final String title;
  final String description;

  final Color categoryColor;
  final Color textColor;

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  final bool isExample;

  const NoteCard({
    super.key,
    required this.category,
    required this.title,
    required this.description,
    required this.categoryColor,
    required this.textColor,
    required this.onEdit,
    required this.onDelete,
    this.isExample = false,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(
          color: AppColors.navy,
          width: 0.7,
        ),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // CATEGORY LABEL AND ACTION BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [

              // Category label.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: categoryColor,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              // EDIT AND DELETE BUTTONS.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Existing edit button.
                  NoteEditButton(
                    onPressed: onEdit,
                  ),

                  // New delete button.
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 22,
                    ),
                    tooltip: 'Delete note',
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          // NOTE TITLE.
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 5),

          // NOTE DESCRIPTION.
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.navy,
            ),
          ),

          // EXAMPLE NOTE LABEL.
          if (isExample) ...[
            const SizedBox(height: 8),

            const Text(
              'Example note',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.brown,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
