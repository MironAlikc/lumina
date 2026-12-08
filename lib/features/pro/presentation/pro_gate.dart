import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';

enum ProFeature { monobank, receipts, budgets, backup }

/// Call at the start of a Pro feature:
/// `if (!await requirePro(context, ProFeature.receipts)) return;`
/// Shows the paywall (with that feature highlighted) when needed and
/// returns whether the user has Pro afterwards.
Future<bool> requirePro(BuildContext context, ProFeature feature) async {
  if (context.read<ProCubit>().state) return true;
  await context.pushNamed<void>('pro', extra: feature);
  return context.mounted && context.read<ProCubit>().state;
}
