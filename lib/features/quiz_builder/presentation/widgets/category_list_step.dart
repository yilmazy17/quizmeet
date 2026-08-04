import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/category.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../pages/add_question_page.dart';
import '../pages/category_questions_review_page.dart';

class CategoryListStep extends StatelessWidget {
  const CategoryListStep({super.key, this.tutorialsEnabled = false});

  final bool tutorialsEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final locale = Localizations.localeOf(context).languageCode;
    final bloc = context.watch<QuizBuilderBloc>();
    final state = bloc.state;

    return ListView.separated(
      itemCount: state.draft.categorySelections.length,
      separatorBuilder: (_, _) => const SizedBox(height: 9),
      itemBuilder: (context, index) {
        final selection = state.draft.categorySelections[index];
        Category? category;
        for (final candidate in state.categories) {
          if (candidate.id == selection.categoryId) {
            category = candidate;
            break;
          }
        }
        final categoryName =
            category?.localizedName(locale) ?? selection.categoryId;
        final subcategoryName = selection.subcategoryId == null
            ? null
            : (state.subcategoriesByCategory[selection.categoryId] ?? [])
                  .where((s) => s.id == selection.subcategoryId)
                  .map((s) => s.localizedName(locale))
                  .firstOrNullSafe();
        final displayName = subcategoryName == null
            ? categoryName
            : '$categoryName · $subcategoryName';
        final count = state.draft.questionCountFor(selection.categoryId);
        final hasQuestions = count > 0;

        return AppCard(
          borderRadius: AppRadii.listRow,
          onTap: () => Navigator.of(context).push(
            FadePageRoute(
              builder: (_) => BlocProvider.value(
                value: bloc,
                child: hasQuestions
                    ? CategoryQuestionsReviewPage(
                        categorySelection: selection,
                        categoryDisplayName: displayName,
                        tutorialsEnabled: tutorialsEnabled,
                      )
                    : AddQuestionPage(
                        categorySelection: selection,
                        categoryDisplayName: displayName,
                        tutorialsEnabled: tutorialsEnabled,
                      ),
              ),
            ),
          ),
          child: Row(
            children: [
              AppAvatar(
                label: displayName.isEmpty
                    ? '?'
                    : displayName.substring(0, 1).toUpperCase(),
                size: 40,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasQuestions
                          ? l10n.questionsAddedCount(count)
                          : l10n.noQuestionsYetWarning,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: hasQuestions
                            ? brand.muted
                            : Theme.of(context).colorScheme.primary,
                        fontWeight: hasQuestions ? null : FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (!hasQuestions)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: brand.elevatedSurface,
                    borderRadius: AppRadii.pill,
                  ),
                  child: Text(
                    l10n.addQuestionAction,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

extension _FirstOrNullSafe<T> on Iterable<T> {
  T? firstOrNullSafe() {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
