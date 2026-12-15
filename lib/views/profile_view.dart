import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../theme/app_colors.dart';
import '../widgets/festival_tile.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.user,
    this.demoLabel,
    required this.events,
    required this.favorites,
    required this.onFavorite,
    required this.onNavigate,
    required this.onOpenFestival,
    required this.onManage,
    required this.onSignOut,
  });

  final AppUser user;
  final String? demoLabel;
  final List<Festival> events;
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;
  final ValueChanged<int> onNavigate;
  final ValueChanged<Festival> onOpenFestival;
  final VoidCallback onManage;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final savedFestivals = events
        .where((festival) => favorites.contains(festival.id))
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          const Text(
            'Mi perfil',
            style: TextStyle(
              color: punoNavy,
              fontFamily: 'Lora',
              letterSpacing: -.45,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 29,
                  backgroundColor: Color(0xFFE3F0EB),
                  backgroundImage: user.photoUrl == null
                      ? null
                      : NetworkImage(user.photoUrl!),
                  child: user.photoUrl == null
                      ? const Icon(
                          Icons.person_rounded,
                          color: punoBlue,
                          size: 31,
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: punoNavy,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        demoLabel ?? user.role.label,
                        style: TextStyle(
                          color: Color(0xFF566D6C),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.tonalIcon(
            onPressed: onManage,
            icon: Icon(
              user.role == AppRole.admin
                  ? Icons.admin_panel_settings_rounded
                  : user.role == AppRole.tourist
                  ? Icons.verified_user_outlined
                  : Icons.dashboard_customize_outlined,
            ),
            label: Text(
              demoLabel != null
                  ? 'Cambiar perfil de ejemplo'
                  : user.role == AppRole.admin
                  ? 'Panel de administración'
                  : user.role == AppRole.tourist
                  ? 'Registrar organizador, empresa o comparsa'
                  : 'Panel de gestión',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await onSignOut();
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(
              demoLabel != null ? 'Volver a invitado' : 'Cerrar sesión',
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Mis favoritos',
                  style: TextStyle(
                    color: punoNavy,
                    fontFamily: 'Lora',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${savedFestivals.length} guardados',
                style: const TextStyle(color: Color(0xFF566D6C), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (savedFestivals.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.favorite_border_rounded,
                    color: punoBlue,
                    size: 30,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aún no tienes favoritos',
                    style: TextStyle(
                      color: punoNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Guarda una festividad para encontrarla aquí.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF566D6C), fontSize: 12),
                  ),
                  TextButton(
                    onPressed: () => onNavigate(1),
                    child: const Text('Explorar festividades'),
                  ),
                ],
              ),
            )
          else
            for (final festival in savedFestivals) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 178,
                child: FestivalTile(
                  festival: festival,
                  isFavorite: true,
                  onTap: () => onOpenFestival(festival),
                  onFavorite: () => onFavorite(festival.id),
                ),
              ),
            ],
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F0EB),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: punoBlue),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tus favoritos se guardan en tu cuenta y se sincronizan con Firebase.',
                    style: TextStyle(
                      color: punoNavy,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
