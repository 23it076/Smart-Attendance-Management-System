import 'package:flutter/material.dart';

class GroupSelector extends StatelessWidget {
  final List<Map<String, String>> groups;
  final String? selectedGroupId;
  final ValueChanged<String?> onGroupSelected;

  const GroupSelector({
    super.key,
    required this.groups,
    required this.selectedGroupId,
    required this.onGroupSelected,
  });

  static const Color _primaryIndigo = Color(0xFF3F51B5);
  static const Color _vibrantPurple = Color(0xFF9C27B0);

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: groups.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final isSelected = isAll
              ? selectedGroupId == null
              : groups[index - 1]['id'] == selectedGroupId;
          final label = isAll ? 'All Subjects' : groups[index - 1]['name']!;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: FilterChip(
              selected: isSelected,
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              avatar: isAll && isSelected
                  ? const Icon(Icons.all_inclusive, color: Colors.white, size: 16)
                  : isAll
                      ? Icon(Icons.all_inclusive, color: Colors.grey.shade500, size: 16)
                      : null,
              backgroundColor: Colors.grey.shade100,
              selectedColor: _primaryIndigo,
              side: BorderSide(
                color: isSelected ? _vibrantPurple : Colors.grey.shade200,
                width: isSelected ? 1.5 : 1,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              showCheckmark: false,
              onSelected: (_) {
                onGroupSelected(isAll ? null : groups[index - 1]['id']);
              },
            ),
          );
        },
      ),
    );
  }
}
