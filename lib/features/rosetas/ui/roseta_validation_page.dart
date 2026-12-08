import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/rosetas_cubit.dart';
import '../logic/rosetas_state.dart';
import 'widgets/validation_result_card.dart';

class RosetaValidationPage extends StatefulWidget {
  const RosetaValidationPage({super.key});

  @override
  State<RosetaValidationPage> createState() => _RosetaValidationPageState();
}

class _RosetaValidationPageState extends State<RosetaValidationPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();

  @override
  void dispose() {
    _placaCtrl.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<RosetasCubit>().validateByPlate(_placaCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Validar Roseta por Placa',
            subtitle:
                'Verifica vigencia semestral, vehículo coincidente, área y sanciones',
          ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Placa',
                    hint: 'Ej: 1234ABC',
                    controller: _placaCtrl,
                    prefixIcon: Icons.pin_outlined,
                    validator: Validators.placa,
                    inputFormatters: [
                      AppInputFormatters.placa,
                      AppInputFormatters.maxLength(10),
                    ],
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _search,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(56, 52),
                    ),
                    child: const Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: BlocBuilder<RosetasCubit, RosetasState>(
              builder: (context, state) {
                if (state is RosetasLoading) {
                  return const LoadingIndicator(message: 'Validando roseta...');
                }
                if (state is RosetaValidated) {
                  return SingleChildScrollView(
                    child: ValidationResultCard(validation: state.validation),
                  );
                }
                if (state is RosetasError) {
                  return ErrorView(
                    message: state.message,
                    onRetry: _search,
                  );
                }
                return const EmptyView(
                  message:
                      'Ingresa una placa para verificar vigencia, área y estado de sanción',
                  icon: Icons.fact_check_outlined,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
