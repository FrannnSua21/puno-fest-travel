import 'package:flutter/material.dart';

import '../services/demo_catalog.dart';
import '../models/festival.dart';
import '../theme/app_colors.dart';

class Community extends StatelessWidget {
  const Community({
    super.key,
    required this.open,
    required this.select,
    required this.active,
  });
  final ValueChanged<Festival> open;
  final ValueChanged<DemoMember> select;
  final DemoMember? active;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Comunidad de Puno')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      children: [
        const Text(
          'Perfiles e historias de demostración. Cada cuenta tiene favoritos propios durante esta sesión.',
          style: TextStyle(color: punoMuted),
        ),
        const SizedBox(height: 18),
        for (final (i, m) in members.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: i.isEven
                            ? punoMist
                            : const Color(0xffF8EADD),
                        foregroundColor: i.isEven ? punoBlue : punoOchre,
                        child: Text(m.initials),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.name,
                              style: editorial.copyWith(fontSize: 18),
                            ),
                            Text(
                              '${m.interest} · Desde ${m.since}',
                              style: const TextStyle(
                                color: punoMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (m == active)
                        const Icon(Icons.check_circle, color: punoBlue),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    [
                      'Febrero 2026 · Candelaria',
                      'Agosto 2026 · Parada Universitaria',
                      'Julio 2025 · Feria textil',
                      'Junio 2025 · Ronda de sikuris',
                      'Junio 2026 · San Juan',
                      'Noviembre 2024 · Aniversario de Puno',
                      'Abril 2026 · Sabores de la quinua',
                      'Agosto 2025 · Cine universitario',
                    ][i],
                    style: const TextStyle(
                      color: punoBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(m.note),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final f in DemoCatalog.events.where(
                        (e) => e.organizerId == 'demo-$i',
                      ))
                        ActionChip(
                          label: Text(f.name, overflow: TextOverflow.ellipsis),
                          onPressed: () => open(f),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: m == active
                        ? null
                        : () {
                            Navigator.pop(context);
                            select(m);
                          },
                    icon: const Icon(Icons.switch_account_outlined, size: 17),
                    label: Text(
                      m == active ? 'Perfil activo' : 'Probar este perfil',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class CommunityPreview extends StatelessWidget {
  const CommunityPreview({super.key, required this.show});
  final VoidCallback show;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      onTap: show,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: SizedBox(
        width: 68,
        height: 40,
        child: Stack(
          children: [
            for (int i = 0; i < 3; i++)
              Positioned(
                left: i * 17.0,
                top: 3,
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: [punoBlue, punoOchre, punoNavy][i],
                    child: Text(
                      members[i].initials,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      title: const Text(
        'Comunidad',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${members.length} perfiles de ejemplo',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
    ),
  );
}
