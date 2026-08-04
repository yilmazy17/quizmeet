import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/quiz_draft.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';

class CategorySelectionStep extends StatelessWidget {
  const CategorySelectionStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final state = context.watch<QuizBuilderBloc>().state;
    final locale = state.draft.language.code;

    if (state.isLoadingCategories) {
      return const AppLoadingIndicator();
    }

    final selections = state.draft.categorySelections;
    final selectedIds = selections.map((s) => s.categoryId).toSet();
    final availableCategories = state.categories
        .where((c) => !selectedIds.contains(c.id))
        .toList();
    final canAddMore = selections.length < kQuizCategoryCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.quizLanguageLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.quizLanguageHelper,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 10),
        SegmentedButton<QuizLanguage>(
          segments: [
            ButtonSegment(
              value: QuizLanguage.turkish,
              label: Text(l10n.quizLanguageTurkish),
            ),
            ButtonSegment(
              value: QuizLanguage.english,
              label: Text(l10n.quizLanguageEnglish),
            ),
          ],
          selected: {state.draft.language},
          onSelectionChanged: (selection) => context
              .read<QuizBuilderBloc>()
              .add(QuizBuilderLanguageChanged(selection.single)),
        ),
        const SizedBox(height: 18),
        StepProgressBar(current: selections.length, total: kQuizCategoryCount),
        const SizedBox(height: 18),
        if (canAddMore)
          DropdownButtonFormField<String>(
            key: ValueKey(selections.length),
            initialValue: null,
            isExpanded: true,
            hint: Text(l10n.quizBuilderCategoryDropdownHint),
            items: availableCategories
                .map(
                  (c) => DropdownMenuItem(
                    value: c.id,
                    child: Text(c.localizedName(locale)),
                  ),
                )
                .toList(),
            onChanged: (categoryId) {
              if (categoryId == null) return;
              final bloc = context.read<QuizBuilderBloc>();
              bloc.add(QuizBuilderCategoryToggled(categoryId));
              bloc.add(QuizBuilderCategoryFocused(categoryId));
            },
          ),
        const SizedBox(height: 16),
        Expanded(
          child: selections.isEmpty
              ? Center(
                  child: Text(
                    l10n.quizBuilderPickCategoryHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                )
              : ListView.separated(
                  itemCount: selections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final selection = selections[index];
                    Category? category;
                    for (final candidate in state.categories) {
                      if (candidate.id == selection.categoryId) {
                        category = candidate;
                        break;
                      }
                    }
                    if (category == null) return const SizedBox.shrink();
                    return _CategoryCard(
                      category: category,
                      selection: selection,
                      expanded: state.focusedCategoryId == selection.categoryId,
                      locale: locale,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selection,
    required this.expanded,
    required this.locale,
  });

  final Category category;
  final QuizCategorySelection selection;
  final bool expanded;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final colorScheme = Theme.of(context).colorScheme;
    final state = context.watch<QuizBuilderBloc>().state;
    final subcategories =
        state.subcategoriesByCategory[category.id] ?? const [];
    final loadingSubcategories = state.loadingSubcategoriesFor == category.id;

    return AppCard(
      borderRadius: AppRadii.listRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category.localizedName(locale),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                borderRadius: AppRadii.pill,
                child: InkWell(
                  borderRadius: AppRadii.pill,
                  onTap: () => context.read<QuizBuilderBloc>().add(
                    QuizBuilderCategoryFocused(category.id),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient: brand.gradient,
                      borderRadius: AppRadii.pill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.quizBuilderDetailAction,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: brand.onGradient,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 15,
                          color: brand.onGradient,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => context.read<QuizBuilderBloc>().add(
                    QuizBuilderCategoryRemoved(category.id),
                  ),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (expanded) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: brand.border),
            const SizedBox(height: 10),
            loadingSubcategories
                ? const AppLoadingIndicator()
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: subcategories.map((sub) {
                      final subSelected = selection.subcategoryId == sub.id;
                      return AppChip(
                        label: sub.localizedName(locale),
                        selected: subSelected,
                        onTap: () => context.read<QuizBuilderBloc>().add(
                          QuizBuilderSubcategoryChosen(
                            categoryId: category.id,
                            subcategoryId: subSelected ? null : sub.id,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ],
      ),
    );
  }
}
