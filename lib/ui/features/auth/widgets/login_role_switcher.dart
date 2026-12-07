import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';

/// Pengalih peran Owner/Kasir pada kartu login.
class LoginRoleSwitcher extends StatelessWidget {
  const LoginRoleSwitcher({
    super.key,
    required this.selectedRole,
    required this.onChanged,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SyaqilTokens.colorBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SyaqilTokens.colorBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _RoleOption(
              key: const Key('role_tab_owner'),
              title: 'Owner / Admin',
              subtitle: 'Desi Gusrianita',
              selected: selectedRole == UserRole.owner,
              onTap: () => onChanged(UserRole.owner),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _RoleOption(
              key: const Key('role_tab_cashier'),
              title: 'Kasir',
              subtitle: 'Karyawan',
              selected: selectedRole == UserRole.cashier,
              onTap: () => onChanged(UserRole.cashier),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? SyaqilTokens.colorPrimary : SyaqilTokens.colorWhite,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected
                    ? SyaqilTokens.colorWhite
                    : SyaqilTokens.colorInk,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected
                    ? SyaqilTokens.colorPrimarySoft
                    : SyaqilTokens.colorSlate,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empat keunggulan outlet di bagian bawah layar login.
class LoginTrustBadges extends StatelessWidget {
  const LoginTrustBadges({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.bolt, 'Proses Cepat'),
      (Icons.checkroom, 'Hasil Bersih'),
      (Icons.verified, 'Terpercaya'),
      (Icons.favorite_border, 'Ramah'),
    ];
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: 16,
      runSpacing: 12,
      children: [
        for (final item in items)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: SyaqilTokens.colorPrimarySoft,
                child: Icon(
                  item.$1,
                  size: 18,
                  color: SyaqilTokens.colorPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.$2,
                style: const TextStyle(
                  color: SyaqilTokens.colorInk,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
