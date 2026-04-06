import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

enum SortOption { name, time, id }
enum SortDirection { ascending, descending }

class SortFilterBar extends StatelessWidget {
  final SortOption currentSort;
  final SortDirection currentDirection;
  final ValueChanged<SortOption> onSortChanged;
  final VoidCallback onDirectionToggled;

  const SortFilterBar({
    super.key,
    required this.currentSort,
    required this.currentDirection,
    required this.onSortChanged,
    required this.onDirectionToggled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.sort_rounded, color: AppTheme.accentCyan, size: 18),
          const SizedBox(width: 8),
          Text(
            'Sort by:',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          _buildChip('Name', SortOption.name),
          const SizedBox(width: 6),
          _buildChip('Time', SortOption.time),
          const SizedBox(width: 6),
          _buildChip('ID', SortOption.id),
          const Spacer(),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onDirectionToggled,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AnimatedRotation(
                  turns: currentDirection == SortDirection.descending ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    color: AppTheme.accentCyan,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, SortOption option) {
    final isSelected = currentSort == option;
    return GestureDetector(
      onTap: () => onSortChanged(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentCyan : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.accentCyan : Colors.grey.shade200,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
