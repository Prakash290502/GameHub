import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../models/category_model.dart';
import '../../models/game_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../routes/route_names.dart';
import '../../theme/text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/myapp_banner.dart';
import '../../widgets/myapp_error_widget.dart';
import '../../widgets/myapp_game_card.dart';
import '../../widgets/myapp_loader.dart';
import '../../widgets/myapp_section_title.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<GameProvider>();
      if (provider.allGames.isEmpty) {
        provider.loadGames();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final games = context.watch<GameProvider>();

    return Scaffold(
      body: SafeArea(
        child: games.loading && games.allGames.isEmpty
            ? const MyAppLoader(message: 'Loading catalog...')
            : games.error != null && games.allGames.isEmpty
                ? MyAppErrorWidget(
                    message: games.error!,
                    onRetry: games.loadGames,
                  )
                : RefreshIndicator(
                    onRefresh: games.loadGames,
                    color: AppColors.primary,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: ResponsiveLayout(
                            padding: EdgeInsets.zero,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                Responsive.horizontalPadding(context),
                                AppSizes.paddingMd,
                                Responsive.horizontalPadding(context),
                                0,
                              ),
                              child: _ProfileHeader(name: auth.userName ?? 'Gamer'),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ResponsiveLayout(
                            padding: EdgeInsets.zero,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.horizontalPadding(context),
                                vertical: AppSizes.paddingMd,
                              ),
                              child: MyAppBannerSlider(items: games.banners),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ResponsiveLayout(
                            child: _CategoryRow(
                              categories: games.categories,
                              onSelect: games.setCategory,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ResponsiveLayout(
                            child: _HorizontalGameSection(
                              title: 'Featured Games',
                              games: games.featured,
                              actionLabel: 'View all',
                              onAction: () => context.push(RouteNames.games),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ResponsiveLayout(
                            child: _HorizontalGameSection(
                              title: 'Trending Now',
                              games: games.trending,
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary.withValues(alpha: 0.3),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: AppTextStyles.titleLarge(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hey, $name', style: AppTextStyles.titleLarge()),
              Text(
                'What are you playing today?',
                style: AppTextStyles.bodyMedium(),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_outlined),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.onSelect,
  });

  final List<CategoryModel> categories;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MyAppSectionTitle(title: 'Categories'),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final cat = categories[i];
              return GestureDetector(
                onTap: () {
                  onSelect(cat.name);
                  context.push(RouteNames.games);
                },
                child: Container(
                  width: 88,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(cat.icon, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(
                        cat.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _HorizontalGameSection extends StatelessWidget {
  const _HorizontalGameSection({
    required this.title,
    required this.games,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<GameModel> games;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        MyAppSectionTitle(
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        SizedBox(
          height: AppSizes.gameCardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: games.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final game = games[i];
              return MyAppGameCard(
                game: game,
                onTap: () => context.push(RouteNames.gameDetailPath(game.id)),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
