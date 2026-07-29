import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../domain/entities/quiz_draft.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';

class CategorySelectionStep extends StatelessWidget {
  const CategorySelectionStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final locale = Localizations.localeOf(context).languageCode;
    final state = context.watch<QuizBuilderBloc>().state;

    if (state.isLoadingCategories) {
      return const AppLoadingIndicator();
    }

    final selectedIds = state.draft.categorySelections.map((s) => s.categoryId).toSet();
    final focusedId = state.focusedCategoryId;
    QuizCategorySelection? focusedSelection;
    if (focusedId != null) {
      for (final selection in state.draft.categorySelections) {
        if (selection.categoryId == focusedId) {
          focusedSelection = selection;
          break;
        }
      }
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 7,
              runSpacing: 7,
              children: state.categories.map((category) {
                final selected = selectedIds.contains(category.id);
                return AppChip(
                  label: category.localizedName(locale),
                  selected: selected,
                  onTap: () {
                    final bloc = context.read<QuizBuilderBloc>();
                    bloc.add(QuizBuilderCategoryToggled(category.id));
                    if (!selected) {
                      bloc.add(QuizBuilderCategoryFocused(category.id));
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ),
        const Divider(height: 24),
        Expanded(
          child: focusedSelection == null
              ? Center(
                  child: Text(
                    l10n.quizBuilderPickCategoryHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quizBuilderSelectedLabel(
                        state.categories.firstWhere((c) => c.id == focusedSelection!.categoryId).localizedName(locale),
                      ),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: brand.muted),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: state.loadingSubcategoriesFor == focusedId
                          ? const AppLoadingIndicator()
                          : SingleChildScrollView(
                              child: Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: (state.subcategoriesByCategory[focusedId] ?? []).map((sub) {
                                  final selected = focusedSelection!.subcategoryId == sub.id;
                                  return AppChip(
                                    label: sub.localizedName(locale),
                                    selected: selected,
                                    onTap: () => context.read<QuizBuilderBloc>().add(
                                          QuizBuilderSubcategoryChosen(
                                            categoryId: focusedId!,
                                            subcategoryId: selected ? null : sub.id,
                                          ),
                                        ),
                                  );
                                }).toList(),
                              ),
                            ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
