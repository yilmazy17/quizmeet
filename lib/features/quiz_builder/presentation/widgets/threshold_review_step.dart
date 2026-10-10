import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/category.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';

class ThresholdReviewStep extends StatelessWidget {
  const ThresholdReviewStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final bloc = context.watch<QuizBuilderBloc>();
    final state = bloc.state;
    final locale = state.draft.language.code;
    final total = state.draft.totalQuestionCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Fixed — stays visible while the question list below scrolls.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: state.draft.threshold > 1
                  ? () => bloc.add(
                      QuizBuilderThresholdChanged(state.draft.threshold - 1),
                    )
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            const SizedBox(width: 12),
            Text.rich(
              TextSpan(
                text: '${state.draft.threshold}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                children: [
                  TextSpan(
                    text: ' / $total',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: brand.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: state.draft.threshold < total
                  ? () => bloc.add(
                      QuizBuilderThresholdChanged(state.draft.threshold + 1),
                    )
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.quizBuilderStep3Subtitle(total),
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            children: [
              Text(
                l10n.myQuestionsLabel,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: brand.muted),
              ),
              const SizedBox(height: 9),
              ...state.draft.questions.map((question) {
                Category? category;
                for (final candidate in state.categories) {
                  if (candidate.id == question.categoryId) {
                    category = candidate;
                    break;
                  }
                }
                final categoryName =
                    category?.localizedName(locale) ?? question.categoryId;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: AppCard(
                    borderRadius: AppRadii.listRow,
                    onTap: () => bloc.add(
                      QuizBuilderSlotEditRequested(question.localId),
                    ),
                    child: Row(
                      children: [
                        AppAvatar(
                          label: categoryName.isEmpty
                              ? '?'
                              : categoryName.substring(0, 1).toUpperCase(),
                          size: 40,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                categoryName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                question.questionText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: brand.muted),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
