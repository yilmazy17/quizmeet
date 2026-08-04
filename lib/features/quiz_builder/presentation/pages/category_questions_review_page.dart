import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/quiz_draft.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';
import '../bloc/quiz_builder_state.dart';
import 'add_question_page.dart';

/// Lists the questions already saved for one category so they can be
/// removed, and offers adding another one via [AddQuestionPage].
class CategoryQuestionsReviewPage extends StatelessWidget {
  const CategoryQuestionsReviewPage({
    super.key,
    required this.categorySelection,
    required this.categoryDisplayName,
    this.tutorialsEnabled = false,
  });

  final QuizCategorySelection categorySelection;
  final String categoryDisplayName;
  final bool tutorialsEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final bloc = context.watch<QuizBuilderBloc>();

    return Scaffold(
      appBar: AppBar(title: Text(categoryDisplayName)),
      body: SafeArea(
        child: BlocBuilder<QuizBuilderBloc, QuizBuilderState>(
          builder: (context, state) {
            final questions = state.draft.questions
                .where((q) => q.categoryId == categorySelection.categoryId)
                .toList();
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: questions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        final question = questions[index];
                        return AppCard(
                          borderRadius: AppRadii.listRow,
                          onTap: () => Navigator.of(context).push(
                            FadePageRoute(
                              builder: (_) => BlocProvider.value(
                                value: bloc,
                                child: AddQuestionPage(
                                  categorySelection: categorySelection,
                                  categoryDisplayName: categoryDisplayName,
                                  existingQuestion: question,
                                  tutorialsEnabled: tutorialsEnabled,
                                ),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      question.questionText,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      question.options[question
                                          .correctOptionIndex],
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.secondary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: brand.muted,
                                ),
                                onPressed: () =>
                                    context.read<QuizBuilderBloc>().add(
                                      QuizBuilderQuestionRemoved(
                                        question.localId,
                                      ),
                                    ),
                                tooltip: l10n.deleteAction,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    label: l10n.addQuestionAction,
                    onPressed: () => Navigator.of(context).push(
                      FadePageRoute(
                        builder: (_) => BlocProvider.value(
                          value: bloc,
                          child: AddQuestionPage(
                            categorySelection: categorySelection,
                            categoryDisplayName: categoryDisplayName,
                            tutorialsEnabled: tutorialsEnabled,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
