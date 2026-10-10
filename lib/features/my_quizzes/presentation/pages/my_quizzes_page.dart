import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../../quiz_builder/data/category_cache_service.dart';
import '../../../quiz_builder/domain/entities/category.dart';
import '../../../quiz_builder/presentation/pages/quiz_builder_page.dart';
import '../../domain/entities/my_quiz_summary.dart';
import '../bloc/my_quizzes_bloc.dart';
import '../bloc/my_quizzes_event.dart';
import '../bloc/my_quizzes_state.dart';

class MyQuizzesPage extends StatelessWidget {
  const MyQuizzesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyQuizzesBloc>()..add(const MyQuizzesStarted()),
      child: const _MyQuizzesView(),
    );
  }
}

class _MyQuizzesView extends StatefulWidget {
  const _MyQuizzesView();

  @override
  State<_MyQuizzesView> createState() => _MyQuizzesViewState();
}

class _MyQuizzesViewState extends State<_MyQuizzesView> {
  List<Category>? _categories;

  @override
  void initState() {
    super.initState();
    sl<CategoryCacheService>().categories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
  }

  void _createNewQuiz(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<MyQuizzesBloc>();
    if (!bloc.state.canAddMore) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.myQuizzesLimitReachedMessage)),
        );
      return;
    }
    Navigator.of(context).push(
      FadePageRoute(
        builder: (_) => QuizBuilderPage(
          onPublished: () => bloc.add(const MyQuizzesRefreshRequested()),
        ),
      ),
    );
  }

  void _editQuiz(BuildContext context, String quizId) {
    final bloc = context.read<MyQuizzesBloc>();
    Navigator.of(context).push(
      FadePageRoute(
        builder: (_) => QuizBuilderPage(
          editingQuizId: quizId,
          onPublished: () => bloc.add(const MyQuizzesRefreshRequested()),
        ),
      ),
    );
  }

  Future<void> _deleteQuiz(BuildContext context, String quizId) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<MyQuizzesBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.myQuizzesDeleteConfirmTitle),
        content: Text(l10n.myQuizzesDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.noAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true) bloc.add(MyQuizzesDeleteRequested(quizId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = _categories;

    return PremiumStatusBuilder(
      builder: (context, isPremium) => Scaffold(
        appBar: PremiumAppBar(
          title: l10n.myQuizzesTabLabel,
          isPremium: isPremium,
        ),
        body: SafeArea(
          child: BlocConsumer<MyQuizzesBloc, MyQuizzesState>(
            listenWhen: (previous, current) =>
                current.actionFailure != null &&
                current.actionFailure != previous.actionFailure,
            listener: (context, state) {
              final failure = state.actionFailure;
              if (failure == null) return;
              final message =
                  failure is BusinessRuleFailure &&
                      failure.code == 'cannot-delete-active-quiz'
                  ? l10n.myQuizzesCannotDeleteActiveMessage
                  : l10n.genericErrorTitle;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(message)));
            },
            builder: (context, state) {
              if (state.isLoading && state.quizzes.isEmpty) {
                return const AppLoadingIndicator();
              }

              final Widget content;
              if (state.failure != null && state.quizzes.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.genericErrorTitle,
                  action: AppPrimaryButton(
                    label: l10n.retryAction,
                    onPressed: () => context.read<MyQuizzesBloc>().add(
                      const MyQuizzesRefreshRequested(),
                    ),
                  ),
                );
              } else if (state.quizzes.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.myQuizzesEmptyTitle,
                  subtitle: l10n.myQuizzesEmptySubtitle,
                  action: AppPrimaryButton(
                    label: l10n.myQuizzesCreateNewAction,
                    onPressed: () => _createNewQuiz(context),
                  ),
                );
              } else {
                content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final quiz in state.orderedQuizzes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _QuizCard(
                          quiz: quiz,
                          categories: categories,
                          isBusy: state.busyQuizId == quiz.quizId,
                          onEdit: () => _editQuiz(context, quiz.quizId),
                          onActivate: quiz.isActive
                              ? null
                              : () => context.read<MyQuizzesBloc>().add(
                                  MyQuizzesActivateRequested(quiz.quizId),
                                ),
                          onDelete: quiz.isActive
                              ? null
                              : () => _deleteQuiz(context, quiz.quizId),
                        ),
                      ),
                    const SizedBox(height: 12),
                    AppSecondaryButton(
                      label: l10n.myQuizzesCreateNewAction,
                      onPressed: () => _createNewQuiz(context),
                    ),
                  ],
                );
              }

              // Always an always-scrollable list, even for the centered
              // messages, so pull-to-refresh keeps working regardless of
              // state (see the same fix on Browse/Chat's list pages).
              return RefreshIndicator(
                onRefresh: () async => context.read<MyQuizzesBloc>().add(
                  const MyQuizzesRefreshRequested(),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (state.quizzes.isEmpty)
                        SizedBox(height: constraints.maxHeight, child: content)
                      else
                        content,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: brand.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.quiz,
    required this.categories,
    required this.isBusy,
    required this.onEdit,
    required this.onActivate,
    required this.onDelete,
  });

  final MyQuizSummary quiz;
  final List<Category>? categories;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback? onActivate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final categoryList = categories;

    return AppCard(
      borderRadius: AppRadii.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (categoryList == null)
            const AppLoadingIndicator()
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final categoryId in quiz.categoryIds)
                  AppChip(
                    label: _nameFor(
                      categoryList,
                      categoryId,
                      quiz.language.code,
                    ),
                    selected: false,
                  ),
              ],
            ),
          const SizedBox(height: 9),
          AppChip(
            label: quiz.language == QuizLanguage.turkish
                ? l10n.quizLanguageTurkish
                : l10n.quizLanguageEnglish,
            selected: true,
          ),
          Text(
            l10n.myQuizzesQuestionCount(quiz.questionCount),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: brand.muted),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.myQuizzesThresholdLabel(quiz.threshold, quiz.questionCount),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: brand.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (quiz.isActive)
                AppChip(label: l10n.myQuizzesActiveBadge, selected: true)
              else
                Expanded(
                  child: AppSecondaryButton(
                    label: l10n.myQuizzesActivateAction,
                    isLoading: isBusy,
                    onPressed: isBusy ? null : onActivate,
                  ),
                ),
              const Spacer(),
              IconButton(
                onPressed: isBusy ? null : onEdit,
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.myQuizzesEditAction,
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: isBusy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.deleteAction,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _nameFor(List<Category> categories, String categoryId, String locale) {
    for (final category in categories) {
      if (category.id == categoryId) return category.localizedName(locale);
    }
    return categoryId;
  }
}
