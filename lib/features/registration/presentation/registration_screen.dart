// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../domain/registration_controller.dart';
// import '../../../app/localization/localization_extension.dart';
//
// class RegistrationScreen extends StatelessWidget {
//   const RegistrationScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => RegistrationController(),
//       child: const _RegistrationView(),
//     );
//   }
// }
//
// class _RegistrationView extends StatelessWidget {
//   const _RegistrationView();
//
//   static const _tehsils = [
//     'indore', 'dewas', 'ujjain', 'bhopal', 'ratlam', 'other',
//   ];
//   static const _districts = [
//     'indore', 'dewas', 'ujjain', 'bhopal', 'ratlam', 'gwalior', 'other',
//   ];
//   static const _religions = ['hindu'];
//   static const _castes = ['khati'];
//   static const _disabilities = [
//     'none', 'visual', 'hearing', 'mobility', 'speech', 'other',
//   ];
//
//   static const _stepIcons = [
//     Icons.person_outline_rounded,
//     Icons.home_outlined,
//     Icons.family_restroom_rounded,
//     Icons.accessibility_new_rounded,
//     Icons.verified_user_outlined,
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     final c = context.watch<RegistrationController>();
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;
//
//     final titles = [
//       context.tr('basic_info'),
//       context.tr('address_economic'),
//       context.tr('religion_gotra_birth'),
//       context.tr('physical_details'),
//       context.tr('verification_photos'),
//     ];
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(context.tr('registration_title')),
//         leading: c.step > 0
//             ? IconButton(
//           onPressed: c.previous,
//           icon: const Icon(Icons.arrow_back_rounded),
//         )
//             : null,
//       ),
//       body: SafeArea(
//         child: Form(
//           key: c.formKey,
//           child: Column(
//             children: [
//               _ProgressHeader(
//                 step: c.step,
//                 total: 5,
//                 title: titles[c.step],
//                 icon: _stepIcons[c.step],
//               ),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//                   child: AnimatedSwitcher(
//                     duration: const Duration(milliseconds: 260),
//                     switchInCurve: Curves.easeOutCubic,
//                     switchOutCurve: Curves.easeInCubic,
//                     transitionBuilder: (child, anim) => FadeTransition(
//                       opacity: anim,
//                       child: SlideTransition(
//                         position: Tween<Offset>(
//                           begin: const Offset(0.05, 0),
//                           end: Offset.zero,
//                         ).animate(anim),
//                         child: child,
//                       ),
//                     ),
//                     child: KeyedSubtree(
//                       key: ValueKey(c.step),
//                       child: _buildStep(context, c),
//                     ),
//                   ),
//                 ),
//               ),
//               _BottomBar(
//                 label: c.step == 4
//                     ? context.tr('complete_registration')
//                     : context.tr('next'),
//                 onPressed: () {
//                   final submitted = c.next();
//                   if (submitted &&
//                       c.documentError == null &&
//                       c.birthDateError == null) {
//                     context.push('/category');
//                   }
//                   if (!submitted && c.stepErrorKey != null) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text(context.tr(c.stepErrorKey!)),
//                         behavior: SnackBarBehavior.floating,
//                         backgroundColor: scheme.error,
//                       ),
//                     );
//                   }
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step builder
//   // ─────────────────────────────────────────────────────────────
//   Widget _buildStep(BuildContext context, RegistrationController c) {
//     switch (c.step) {
//       case 0:
//         return _stepBasic(context, c);
//       case 1:
//         return _stepAddress(context, c);
//       case 2:
//         return _stepFamily(context, c);
//       case 3:
//         return _stepPhysical(context, c);
//       default:
//         return _stepVerification(context, c);
//     }
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Reusable UI pieces (theme-driven)
//   // ─────────────────────────────────────────────────────────────
//   Widget _sectionTitle(BuildContext context, String title, {IconData? icon}) {
//     final scheme = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14, top: 4),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: scheme.primaryContainer.withValues(alpha: 0.6),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon ?? Icons.label_outline,
//                 size: 18, color: scheme.onPrimaryContainer),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               title,
//               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _choiceSection(
//       BuildContext context, {
//         required String title,
//         required List<String> options,
//         required String? value,
//         required ValueChanged<String> onChanged,
//       }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
//         const SizedBox(height: 10),
//         Wrap(
//           spacing: 8,
//           runSpacing: 8,
//           children: options.map((option) {
//             final selected = value == option;
//             return ChoiceChip(
//               label: Text(_localizedChoice(context, option)),
//               selected: selected,
//               showCheckmark: false,
//               onSelected: (_) => onChanged(option),
//               selectedColor: scheme.primaryContainer,
//               backgroundColor: scheme.surface,
//               side: BorderSide(
//                 color: selected ? scheme.primary : scheme.outlineVariant,
//                 width: selected ? 1.4 : 1,
//               ),
//               labelStyle: TextStyle(
//                 color: selected
//                     ? scheme.onPrimaryContainer
//                     : scheme.onSurfaceVariant,
//                 fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//               ),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(99),
//               ),
//             );
//           }).toList(),
//         ),
//         const SizedBox(height: 18),
//       ],
//     );
//   }
//
//   String _localizedChoice(BuildContext context, String option) {
//     const keys = {
//       'engagement': 'engagement',
//       'remarriage': 'remarriage',
//       'boy': 'boy',
//       'girl': 'girl',
//       'yes': 'yes',
//       'no': 'no',
//       'wheatish': 'wheatish',
//       'fair': 'fair',
//       'none': 'none',
//       'visual': 'visual',
//       'hearing': 'hearing',
//       'mobility': 'mobility',
//       'speech': 'speech',
//       'other': 'other',
//     };
//     return context.tr(keys[option] ?? option);
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step 1 — Basic
//   // ─────────────────────────────────────────────────────────────
//   Widget _stepBasic(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(context, context.tr('basic_info'),
//             icon: Icons.person_outline_rounded),
//         _choiceSection(
//           context,
//           title: '${context.tr('marital_status')} *',
//           options: const ['engagement', 'remarriage'],
//           value: c.maritalStatus,
//           onChanged: c.setMaritalStatus,
//         ),
//         _choiceSection(
//           context,
//           title: '${context.tr('gender')} *',
//           options: const ['boy', 'girl'],
//           value: c.gender,
//           onChanged: c.setGender,
//         ),
//         _choiceSection(
//           context,
//           title: context.tr('manglik'),
//           options: const ['yes', 'no'],
//           value: c.manglik,
//           onChanged: c.setManglik,
//         ),
//         AppTextField(
//           controller: c.name,
//           label: '${context.tr('name')} *',
//           hint: context.tr('name'),
//           validator: (v) =>
//           v?.trim().isEmpty ?? true ? context.tr('name_error') : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.fatherName,
//           label: '${context.tr('father_name')} *',
//           validator: (v) => v?.trim().isEmpty ?? true
//               ? context.tr('father_name_error')
//               : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.grandfatherName,
//           label: '${context.tr('grandfather_name')} *',
//           validator: (v) => v?.trim().isEmpty ?? true
//               ? context.tr('grandfather_name_error')
//               : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.mobile,
//           label: context.tr('optional_mobile'),
//           hint: context.tr('mobile_hint'),
//           keyboardType: TextInputType.phone,
//           validator: (v) {
//             if (v == null || v.trim().isEmpty) return null;
//             return v.trim().length == 10 ? null : context.tr('mobile_error');
//           },
//         ),
//       ],
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step 2 — Address
//   // ─────────────────────────────────────────────────────────────
//   Widget _stepAddress(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(context, context.tr('address_economic'),
//             icon: Icons.home_outlined),
//         AppTextField(
//           controller: c.address,
//           label: '${context.tr('address')} *',
//           maxLines: 2,
//           validator: (v) =>
//           v?.trim().isEmpty ?? true ? context.tr('address_error') : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.pinCode,
//           label: '${context.tr('pin_code')} *',
//           keyboardType: TextInputType.number,
//           validator: (v) =>
//           v?.trim().length == 6 ? null : context.tr('pin_error'),
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.tehsil,
//           decoration: InputDecoration(labelText: '${context.tr('tehsil')} *'),
//           items: _tehsils
//               .map((v) =>
//               DropdownMenuItem(value: v, child: Text(context.tr(v))))
//               .toList(),
//           onChanged: c.setTehsil,
//           validator: (v) => v == null ? context.tr('select_tehsil') : null,
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.district,
//           decoration: InputDecoration(labelText: '${context.tr('district')} *'),
//           items: _districts
//               .map((v) =>
//               DropdownMenuItem(value: v, child: Text(context.tr(v))))
//               .toList(),
//           onChanged: c.setDistrict,
//           validator: (v) => v == null ? context.tr('select_district') : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(label: context.tr('state'), hint: c.state, enabled: false),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.financialStatus,
//           label: '${context.tr('financial_status')} *',
//           hint: context.tr('financial_hint'),
//           maxLines: 3,
//           validator: (v) =>
//           v?.trim().isEmpty ?? true ? context.tr('financial_error') : null,
//         ),
//       ],
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step 3 — Family
//   // ─────────────────────────────────────────────────────────────
//   Widget _stepFamily(BuildContext context, RegistrationController c) {
//     final scheme = Theme.of(context).colorScheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(context, context.tr('religion_gotra_birth'),
//             icon: Icons.family_restroom_rounded),
//         DropdownButtonFormField<String>(
//           initialValue: c.religion,
//           decoration: InputDecoration(
//             labelText: '${context.tr('religion_gotra')} *',
//           ),
//           items: _religions
//               .map((v) =>
//               DropdownMenuItem(value: v, child: Text(context.tr(v))))
//               .toList(),
//           onChanged: c.setReligion,
//           validator: (v) => v == null ? context.tr('select_religion') : null,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.gotra,
//           label: context.tr('gotra'),
//           hint: context.tr('gotra'),
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.caste,
//           decoration: InputDecoration(
//             labelText: '${context.tr('caste_community')} *',
//           ),
//           items: _castes
//               .map((v) =>
//               DropdownMenuItem(value: v, child: Text(context.tr(v))))
//               .toList(),
//           onChanged: c.setCaste,
//           validator: (v) => v == null ? context.tr('select_caste') : null,
//         ),
//         const SizedBox(height: 18),
//         _datePickerTile(
//           context,
//           icon: Icons.calendar_month_outlined,
//           label: c.birthDate == null
//               ? '${context.tr('birth_date')} * (DD/MM/YYYY)'
//               : DateFormat('dd/MM/yyyy').format(c.birthDate!),
//           onTap: () async {
//             final date = await showDatePicker(
//               context: context,
//               initialDate:
//               DateTime.now().subtract(const Duration(days: 365 * 21)),
//               firstDate: DateTime(1940),
//               lastDate: DateTime.now(),
//             );
//             if (date != null) c.setBirthDate(date);
//           },
//         ),
//         if (c.birthDateError != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 6, left: 4),
//             child: Text(
//               context.tr(
//                 c.birthDateErrorKey ?? c.birthDateError ?? 'adult_error',
//               ),
//               style: TextStyle(color: scheme.error, fontSize: 12),
//             ),
//           ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.birthPlace,
//           label: '${context.tr('birth_place')} *',
//           validator: (v) => v?.trim().isEmpty ?? true
//               ? context.tr('birth_place_error')
//               : null,
//         ),
//         const SizedBox(height: 14),
//         _datePickerTile(
//           context,
//           icon: Icons.access_time,
//           label: c.birthTime == null
//               ? '${context.tr('birth_time')} *'
//               : '${c.birthTime!.hour.toString().padLeft(2, '0')}:${c.birthTime!.minute.toString().padLeft(2, '0')}',
//           onTap: () async {
//             final time = await showTimePicker(
//               context: context,
//               initialTime: c.birthTime ?? const TimeOfDay(hour: 10, minute: 0),
//             );
//             if (time != null) c.setBirthTime(time);
//           },
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.parentOccupation,
//           label: context.tr('occupation'),
//           hint: context.tr('occupation'),
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.education,
//           label: '${context.tr('education')} *',
//           hint: context.tr('education'),
//           validator: (v) =>
//           v?.trim().isEmpty ?? true ? context.tr('education_error') : null,
//         ),
//       ],
//     );
//   }
//
//   // Modern, theme-driven picker tile (replaces the flat OutlinedButton.icon)
//   Widget _datePickerTile(
//       BuildContext context, {
//         required IconData icon,
//         required String label,
//         required VoidCallback onTap,
//       }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Material(
//       color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
//       borderRadius: BorderRadius.circular(14),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//           child: Row(
//             children: [
//               Icon(icon, color: scheme.primary),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   label,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: scheme.onSurface,
//                   ),
//                 ),
//               ),
//               Icon(Icons.keyboard_arrow_down_rounded,
//                   color: scheme.onSurfaceVariant),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step 4 — Physical
//   // ─────────────────────────────────────────────────────────────
//   Widget _stepPhysical(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(context, context.tr('physical_details'),
//             icon: Icons.accessibility_new_rounded),
//         Row(
//           children: [
//             Expanded(
//               child: DropdownButtonFormField<String>(
//                 initialValue: c.heightFeet,
//                 decoration: InputDecoration(
//                   labelText:
//                   '${context.tr('height')} - ${context.tr('feet')} *',
//                 ),
//                 items: List.generate(5, (i) => '${i + 3}')
//                     .map((v) =>
//                     DropdownMenuItem(value: v, child: Text('$v ft')))
//                     .toList(),
//                 onChanged: c.setHeightFeet,
//                 validator: (v) =>
//                 v == null ? context.tr('required_mark') : null,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: DropdownButtonFormField<String>(
//                 initialValue: c.heightInches,
//                 decoration: InputDecoration(
//                   labelText: '${context.tr('inches')} *',
//                 ),
//                 items: List.generate(12, (i) => '$i')
//                     .map((v) =>
//                     DropdownMenuItem(value: v, child: Text('$v in')))
//                     .toList(),
//                 onChanged: c.setHeightInches,
//                 validator: (v) =>
//                 v == null ? context.tr('required_mark') : null,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.weight,
//           label: '${context.tr('weight')} *',
//           keyboardType: TextInputType.number,
//           validator: (v) {
//             final n = num.tryParse(v ?? '');
//             return n == null || n <= 0 ? context.tr('weight_error') : null;
//           },
//         ),
//         const SizedBox(height: 14),
//         _choiceSection(
//           context,
//           title: context.tr('complexion'),
//           options: const ['wheatish', 'fair'],
//           value: c.color,
//           onChanged: c.setColor,
//         ),
//         const SizedBox(height: 4),
//         _choiceSection(
//           context,
//           title: context.tr('disability'),
//           options: _disabilities,
//           value: c.disabilityCategory,
//           onChanged: c.setDisabilityCategory,
//         ),
//         if (c.disabilityCategory != null && c.disabilityCategory != 'none') ...[
//           AppTextField(
//             controller: c.disabilityDetails,
//             label: '${context.tr('disability_details')} *',
//             hint: context.tr('disability_details'),
//             maxLines: 3,
//             validator: (v) => v?.trim().isEmpty ?? true
//                 ? context.tr('disability_details_error')
//                 : null,
//           ),
//           const SizedBox(height: 14),
//         ],
//         AppTextField(
//           controller: c.maternalAddress,
//           label: context.tr('maternal_address'),
//           hint: context.tr('address'),
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.maternalGrandfatherName,
//           label: context.tr('maternal_grandfather'),
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.maternalUncleName,
//           label: context.tr('maternal_uncle'),
//         ),
//       ],
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Modern photo card
//   // ─────────────────────────────────────────────────────────────
//   Widget _photoCard(
//       BuildContext context, {
//         required String title,
//         required String subtitle,
//         required XFile? file,
//         required VoidCallback onPick,
//         VoidCallback? onClear,
//       }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Container(
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(
//           color: file != null
//               ? scheme.primary.withValues(alpha: 0.5)
//               : scheme.outlineVariant,
//           width: 1.2,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.shadow.withValues(alpha: 0.04),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(18),
//         onTap: onPick,
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Row(
//             children: [
//               Container(
//                 width: 72,
//                 height: 72,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       scheme.primaryContainer.withValues(alpha: 0.7),
//                       scheme.secondaryContainer.withValues(alpha: 0.7),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: file == null
//                     ? Icon(Icons.add_a_photo_outlined, color: scheme.primary)
//                     : ClipRRect(
//                   borderRadius: BorderRadius.circular(14),
//                   child:
//                   Image.file(File(file.path), fit: BoxFit.cover),
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: const TextStyle(fontWeight: FontWeight.w800),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       subtitle,
//                       style: TextStyle(
//                         color: scheme.onSurfaceVariant,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               if (file != null && onClear != null)
//                 IconButton(
//                   onPressed: onClear,
//                   icon: Icon(Icons.close_rounded,
//                       color: scheme.onSurfaceVariant),
//                 )
//               else
//                 Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────────
//   // Step 5 — Verification
//   // ─────────────────────────────────────────────────────────────
//   Widget _stepVerification(BuildContext context, RegistrationController c) {
//     final scheme = Theme.of(context).colorScheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(context, context.tr('verification_photos'),
//             icon: Icons.verified_user_outlined),
//         Text(
//           context.tr('candidate_aadhaar'),
//           style: const TextStyle(fontWeight: FontWeight.w800),
//         ),
//         const SizedBox(height: 10),
//         AppTextField(
//           controller: c.candidateAadhaarNumber,
//           label: '${context.tr('candidate_aadhaar')} *',
//           keyboardType: TextInputType.number,
//           validator: (v) => v?.trim().length == 12
//               ? null
//               : context.tr('candidate_aadhaar_error'),
//         ),
//         const SizedBox(height: 12),
//         _photoCard(
//           context,
//           title: context.tr('aadhaar_document'),
//           subtitle: '${context.tr('document_hint')} *',
//           file: c.candidateAadhaar,
//           onPick: () => c.pickDocument(true, ImageSource.gallery),
//         ),
//         const SizedBox(height: 22),
//         Text(
//           context.tr('guardian_name'),
//           style: const TextStyle(fontWeight: FontWeight.w800),
//         ),
//         const SizedBox(height: 10),
//         AppTextField(
//           controller: c.guardianName,
//           label: '${context.tr('guardian_name')} *',
//           validator: (v) => v?.trim().isEmpty ?? true
//               ? context.tr('guardian_name_error')
//               : null,
//         ),
//         const SizedBox(height: 12),
//         AppTextField(
//           controller: c.guardianRelation,
//           label: context.tr('guardian_relation'),
//           hint: context.tr('guardian_relation'),
//         ),
//         const SizedBox(height: 12),
//         AppTextField(
//           controller: c.guardianAadhaarNumber,
//           label: '${context.tr('guardian_aadhaar')} *',
//           keyboardType: TextInputType.number,
//           validator: (v) => v?.trim().length == 12
//               ? null
//               : context.tr('candidate_aadhaar_error'),
//         ),
//         const SizedBox(height: 12),
//         _photoCard(
//           context,
//           title: context.tr('aadhaar_document'),
//           subtitle: '${context.tr('document_hint')} *',
//           file: c.guardianAadhaar,
//           onPick: () => c.pickDocument(false, ImageSource.gallery),
//         ),
//         if (c.documentError != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 8, left: 4),
//             child: Text(
//               context.tr(
//                 c.documentErrorKey ?? c.documentError ?? 'document_error',
//               ),
//               style: TextStyle(color: scheme.error, fontSize: 12),
//             ),
//           ),
//         const SizedBox(height: 22),
//         Text(
//           context.tr('optional_photos'),
//           style: const TextStyle(fontWeight: FontWeight.w800),
//         ),
//         const SizedBox(height: 10),
//         _photoCard(
//           context,
//           title: context.tr('passport_photo'),
//           subtitle: context.tr('passport_photo_detail'),
//           file: c.passportPhoto,
//           onPick: () => c.pickPhoto(true, ImageSource.gallery),
//         ),
//         const SizedBox(height: 10),
//         _photoCard(
//           context,
//           title: context.tr('full_photo'),
//           subtitle: context.tr('full_photo_detail'),
//           file: c.fullPhoto,
//           onPick: () => c.pickPhoto(false, ImageSource.gallery),
//         ),
//       ],
//     );
//   }
// }
//
// // ═══════════════════════════════════════════════════════════════
// // Progress header — gradient card with animated indicator
// // ═══════════════════════════════════════════════════════════════
// class _ProgressHeader extends StatelessWidget {
//   const _ProgressHeader({
//     required this.step,
//     required this.total,
//     required this.title,
//     required this.icon,
//   });
//
//   final int step;
//   final int total;
//   final String title;
//   final IconData icon;
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     final progress = (step + 1) / total;
//
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             scheme.primary,
//             scheme.secondary,
//           ],
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.primary.withValues(alpha: 0.25),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: scheme.onPrimary.withValues(alpha: 0.18),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(icon, color: scheme.onPrimary, size: 20),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     color: scheme.onPrimary,
//                     fontWeight: FontWeight.w800,
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                     horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: scheme.onPrimary.withValues(alpha: 0.18),
//                   borderRadius: BorderRadius.circular(99),
//                 ),
//                 child: Text(
//                   '${step + 1}/$total',
//                   style: TextStyle(
//                     color: scheme.onPrimary,
//                     fontWeight: FontWeight.w700,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(99),
//             child: TweenAnimationBuilder<double>(
//               tween: Tween(begin: 0, end: progress),
//               duration: const Duration(milliseconds: 400),
//               curve: Curves.easeOutCubic,
//               builder: (_, value, __) => LinearProgressIndicator(
//                 value: value,
//                 minHeight: 8,
//                 backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
//                 color: scheme.onPrimary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ═══════════════════════════════════════════════════════════════
// // Sticky bottom bar with gradient CTA
// // ═══════════════════════════════════════════════════════════════
// class _BottomBar extends StatelessWidget {
//   const _BottomBar({required this.label, required this.onPressed});
//
//   final String label;
//   final VoidCallback onPressed;
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     return Container(
//       padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         border: Border(top: BorderSide(color: scheme.outlineVariant)),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.shadow.withValues(alpha: 0.06),
//             blurRadius: 16,
//             offset: const Offset(0, -4),
//           ),
//         ],
//       ),
//       child: AppButton(label: label, onPressed: onPressed),
//     );
//   }
// }
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/registration_controller.dart';
import '../../../app/localization/localization_extension.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegistrationController(),
      child: const _RegistrationView(),
    );
  }
}

class _RegistrationView extends StatelessWidget {
  const _RegistrationView();

  static const _tehsils = [
    'indore',
    'dewas',
    'ujjain',
    'bhopal',
    'ratlam',
    'other',
  ];
  static const _districts = [
    'indore',
    'dewas',
    'ujjain',
    'bhopal',
    'ratlam',
    'gwalior',
    'other',
  ];
  static const _religions = ['hindu'];
  static const _castes = ['khati'];
  static const _disabilities = [
    'none',
    'visual',
    'hearing',
    'mobility',
    'speech',
    'other',
  ];

  static const _stepIcons = [
    Icons.person_outline_rounded,
    Icons.home_outlined,
    Icons.family_restroom_rounded,
    Icons.accessibility_new_rounded,
    Icons.verified_user_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RegistrationController>();
    final scheme = Theme.of(context).colorScheme;

    final titles = [
      context.tr('basic_info'),
      context.tr('address_economic'),
      c.isRemarriage
          ? context.tr('personal_details')
          : context.tr('religion_gotra_birth'),
      context.tr('physical_details'),
      context.tr('verification_photos'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('registration_title')),
        leading: c.step > 0
            ? IconButton(
                onPressed: c.previous,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
      ),
      body: SafeArea(
        child: Form(
          key: c.formKey,
          child: Column(
            children: [
              _ProgressHeader(
                step: c.step,
                total: 5,
                title: titles[c.step],
                icon: _stepIcons[c.step],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey('${c.step}_${c.maritalStatus}'),
                      child: _buildStep(context, c),
                    ),
                  ),
                ),
              ),
              _BottomBar(
                label: c.step == 4
                    ? context.tr('complete_registration')
                    : context.tr('next'),
                onPressed: () {
                  final submitted = c.next();
                  if (submitted &&
                      c.documentError == null &&
                      c.birthDateError == null) {
                    context.push('/category');
                  }
                  if (!submitted && c.stepErrorKey != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr(c.stepErrorKey!)),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: scheme.error,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, RegistrationController c) {
    switch (c.step) {
      case 0:
        return _stepBasic(context, c);
      case 1:
        return _stepAddress(context, c);
      case 2:
        return _stepFamily(context, c);
      case 3:
        return _stepPhysical(context, c);
      default:
        return _stepVerification(context, c);
    }
  }

  // ── Helpers ──────────────────────────────────────────────────
  Widget _sectionTitle(BuildContext context, String title, {IconData? icon}) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon ?? Icons.label_outline,
              size: 18,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _choiceSection(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String? value,
    required ValueChanged<String> onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final selected = value == option;
            return ChoiceChip(
              label: Text(_localizedChoice(context, option)),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => onChanged(option),
              selectedColor: scheme.primaryContainer,
              backgroundColor: scheme.surface,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 1.4 : 1,
              ),
              labelStyle: TextStyle(
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  String _localizedChoice(BuildContext context, String option) {
    const keys = {
      'engagement': 'engagement',
      'remarriage': 'remarriage',
      'boy': 'boy',
      'girl': 'girl',
      'yes': 'yes',
      'no': 'no',
      'wheatish': 'wheatish',
      'fair': 'fair',
      'none': 'none',
      'visual': 'visual',
      'hearing': 'hearing',
      'mobility': 'mobility',
      'speech': 'speech',
      'other': 'other',
    };
    return context.tr(keys[option] ?? option);
  }

  Widget _datePickerTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required XFile? file,
    required VoidCallback onPick,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (file != null ? scheme.primary : scheme.shadow).withValues(
              alpha: file != null ? .12 : .06,
            ),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: file == null
                    ? Icon(Icons.add_a_photo_outlined, color: scheme.primary)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(file.path), fit: BoxFit.cover),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  // ── Step 0: Basic (common) ───────────────────────────────────
  Widget _stepBasic(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          context.tr('basic_info'),
          icon: Icons.person_outline_rounded,
        ),
        _choiceSection(
          context,
          title: '${context.tr('marital_status')} *',
          options: const ['engagement', 'remarriage'],
          value: c.maritalStatus,
          onChanged: c.setMaritalStatus,
        ),
        _choiceSection(
          context,
          title: '${context.tr('gender')} *',
          options: const ['boy', 'girl'],
          value: c.gender,
          onChanged: c.setGender,
        ),
        _choiceSection(
          context,
          title: context.tr('manglik'),
          options: const ['yes', 'no'],
          value: c.manglik,
          onChanged: c.setManglik,
        ),
        AppTextField(
          controller: c.name,
          label: '${context.tr('name')} *',
          hint: context.tr('name'),
          validator: (v) =>
              v?.trim().isEmpty ?? true ? context.tr('name_error') : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.fatherName,
          label: '${context.tr('father_name')} *',
          validator: (v) => v?.trim().isEmpty ?? true
              ? context.tr('father_name_error')
              : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.grandfatherName,
          label: '${context.tr('grandfather_name')} *',
          validator: (v) => v?.trim().isEmpty ?? true
              ? context.tr('grandfather_name_error')
              : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.mobile,
          label: context.tr('optional_mobile'),
          hint: context.tr('mobile_hint'),
          keyboardType: TextInputType.phone,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return null;
            return v.trim().length == 10 ? null : context.tr('mobile_error');
          },
        ),
      ],
    );
  }

  // ── Step 1: Address ──────────────────────────────────────────
  Widget _stepAddress(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          context.tr('address_economic'),
          icon: Icons.home_outlined,
        ),
        AppTextField(
          controller: c.address,
          label: '${context.tr('address')} *',
          maxLines: 2,
          validator: (v) =>
              v?.trim().isEmpty ?? true ? context.tr('address_error') : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.pinCode,
          label: '${context.tr('pin_code')} *',
          keyboardType: TextInputType.number,
          validator: (v) =>
              v?.trim().length == 6 ? null : context.tr('pin_error'),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: c.tehsil,
          decoration: InputDecoration(labelText: '${context.tr('tehsil')} *'),
          items: _tehsils
              .map(
                (v) => DropdownMenuItem(value: v, child: Text(context.tr(v))),
              )
              .toList(),
          onChanged: c.setTehsil,
          validator: (v) => v == null ? context.tr('select_tehsil') : null,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: c.district,
          decoration: InputDecoration(labelText: '${context.tr('district')} *'),
          items: _districts
              .map(
                (v) => DropdownMenuItem(value: v, child: Text(context.tr(v))),
              )
              .toList(),
          onChanged: c.setDistrict,
          validator: (v) => v == null ? context.tr('select_district') : null,
        ),
        const SizedBox(height: 14),
        AppTextField(label: context.tr('state'), hint: c.state, enabled: false),
        if (c.isEngagement) ...[
          const SizedBox(height: 14),
          AppTextField(
            controller: c.financialStatus,
            label: '${context.tr('financial_status')} *',
            hint: context.tr('financial_hint'),
            maxLines: 3,
            validator: (v) => v?.trim().isEmpty ?? true
                ? context.tr('financial_error')
                : null,
          ),
        ],
      ],
    );
  }

  // ── Step 2: Family / Personal ────────────────────────────────
  Widget _stepFamily(BuildContext context, RegistrationController c) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          c.isRemarriage
              ? context.tr('personal_details')
              : context.tr('religion_gotra_birth'),
          icon: Icons.family_restroom_rounded,
        ),
        DropdownButtonFormField<String>(
          initialValue: c.religion,
          decoration: InputDecoration(labelText: '${context.tr('religion')} *'),
          items: _religions
              .map(
                (v) => DropdownMenuItem(value: v, child: Text(context.tr(v))),
              )
              .toList(),
          onChanged: c.setReligion,
          validator: (v) => v == null ? context.tr('select_religion') : null,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: c.caste,
          decoration: InputDecoration(
            labelText: '${context.tr('caste_community')} *',
          ),
          items: _castes
              .map(
                (v) => DropdownMenuItem(value: v, child: Text(context.tr(v))),
              )
              .toList(),
          onChanged: c.setCaste,
          validator: (v) => v == null ? context.tr('select_caste') : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.gotra,
          label: context.tr('gotra_paternal'),
          hint: context.tr('gotra_paternal'),
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.maternalGotra,
          label: context.tr('gotra_maternal'),
          hint: context.tr('gotra_maternal'),
        ),
        const SizedBox(height: 18),
        _datePickerTile(
          context,
          icon: Icons.calendar_month_outlined,
          label: c.birthDate == null
              ? '${context.tr('birth_date')} * (DD/MM/YYYY)'
              : DateFormat('dd/MM/yyyy').format(c.birthDate!),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now().subtract(
                const Duration(days: 365 * 25),
              ),
              firstDate: DateTime(1940),
              lastDate: DateTime.now(),
            );
            if (date != null) c.setBirthDate(date);
          },
        ),
        if (c.birthDateError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              context.tr(c.birthDateErrorKey ?? 'adult_error'),
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),
        const SizedBox(height: 14),

        // Engagement only
        if (c.isEngagement) ...[
          AppTextField(
            controller: c.birthPlace,
            label: '${context.tr('birth_place')} *',
            validator: (v) => v?.trim().isEmpty ?? true
                ? context.tr('birth_place_error')
                : null,
          ),
          const SizedBox(height: 14),
          _datePickerTile(
            context,
            icon: Icons.access_time,
            label: c.birthTime == null
                ? '${context.tr('birth_time')} *'
                : '${c.birthTime!.hour.toString().padLeft(2, '0')}:${c.birthTime!.minute.toString().padLeft(2, '0')}',
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime:
                    c.birthTime ?? const TimeOfDay(hour: 10, minute: 0),
              );
              if (time != null) c.setBirthTime(time);
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: c.parentOccupation,
            label: context.tr('occupation'),
            hint: context.tr('occupation'),
          ),
        ],

        // Remarriage only – Children
        if (c.isRemarriage) ...[
          Text(
            context.tr('children_count'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: c.sons,
                  label: context.tr('sons'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return context.tr('required_mark');
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  controller: c.daughters,
                  label: context.tr('daughters'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return context.tr('required_mark');
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('children_hint'),
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
        ],

        // Education (common)
        AppTextField(
          controller: c.education,
          label: '${context.tr('education')} *',
          hint: context.tr('education'),
          validator: (v) =>
              v?.trim().isEmpty ?? true ? context.tr('education_error') : null,
        ),

        // Occupation type chips – remarriage only
        if (c.isRemarriage) ...[
          const SizedBox(height: 18),
          Text(
            context.tr('occupation_type'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _occChip(context, c, 'govt', context.tr('govt_job')),
              _occChip(context, c, 'private', context.tr('private_job')),
              _occChip(context, c, 'business', context.tr('business')),
              _occChip(context, c, 'agriculture', context.tr('agriculture')),
            ],
          ),
        ],
      ],
    );
  }

  Widget _occChip(
    BuildContext context,
    RegistrationController c,
    String value,
    String label,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final selected = c.occupationType == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => c.setOccupationType(value),
      selectedColor: scheme.primaryContainer,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
        width: selected ? 1.4 : 1,
      ),
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
    );
  }

  // ── Step 3: Physical ─────────────────────────────────────────
  Widget _stepPhysical(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          context.tr('physical_details'),
          icon: Icons.accessibility_new_rounded,
        ),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: c.heightFeet,
                decoration: InputDecoration(
                  labelText:
                      '${context.tr('height')} - ${context.tr('feet')} *',
                ),
                items: List.generate(5, (i) => '${i + 3}')
                    .map(
                      (v) => DropdownMenuItem(value: v, child: Text('$v ft')),
                    )
                    .toList(),
                onChanged: c.setHeightFeet,
                validator: (v) =>
                    v == null ? context.tr('required_mark') : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: c.heightInches,
                decoration: InputDecoration(
                  labelText: '${context.tr('inches')} *',
                ),
                items: List.generate(12, (i) => '$i')
                    .map(
                      (v) => DropdownMenuItem(value: v, child: Text('$v in')),
                    )
                    .toList(),
                onChanged: c.setHeightInches,
                validator: (v) =>
                    v == null ? context.tr('required_mark') : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: c.weight,
          label: '${context.tr('weight')} *',
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = num.tryParse(v ?? '');
            return n == null || n <= 0 ? context.tr('weight_error') : null;
          },
        ),
        const SizedBox(height: 14),
        _choiceSection(
          context,
          title: context.tr('complexion'),
          options: const ['wheatish', 'fair'],
          value: c.color,
          onChanged: c.setColor,
        ),

        // Disability + maternal details only for engagement
        if (c.isEngagement) ...[
          _choiceSection(
            context,
            title: context.tr('disability'),
            options: _disabilities,
            value: c.disabilityCategory,
            onChanged: c.setDisabilityCategory,
          ),
          if (c.disabilityCategory != null &&
              c.disabilityCategory != 'none') ...[
            AppTextField(
              controller: c.disabilityDetails,
              label: '${context.tr('disability_details')} *',
              maxLines: 3,
              validator: (v) => v?.trim().isEmpty ?? true
                  ? context.tr('disability_details_error')
                  : null,
            ),
            const SizedBox(height: 14),
          ],
          AppTextField(
            controller: c.maternalAddress,
            label: context.tr('maternal_address'),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: c.maternalGrandfatherName,
            label: context.tr('maternal_grandfather'),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: c.maternalUncleName,
            label: context.tr('maternal_uncle'),
          ),
        ],
      ],
    );
  }

  // ── Step 4: Verification ─────────────────────────────────────
  Widget _stepVerification(BuildContext context, RegistrationController c) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          context.tr('verification_photos'),
          icon: Icons.verified_user_outlined,
        ),
        Text(
          context.tr('candidate_aadhaar'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        AppTextField(
          controller: c.candidateAadhaarNumber,
          label: '${context.tr('candidate_aadhaar')} *',
          keyboardType: TextInputType.number,
          validator: (v) => v?.trim().length == 12
              ? null
              : context.tr('candidate_aadhaar_error'),
        ),
        const SizedBox(height: 12),
        _photoCard(
          context,
          title: context.tr('aadhaar_document'),
          subtitle: '${context.tr('document_hint')} *',
          file: c.candidateAadhaar,
          onPick: () => c.pickDocument(true, ImageSource.gallery),
        ),

        // Guardian section only for engagement
        if (c.isEngagement) ...[
          const SizedBox(height: 22),
          Text(
            context.tr('guardian_name'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: c.guardianName,
            label: '${context.tr('guardian_name')} *',
            validator: (v) => v?.trim().isEmpty ?? true
                ? context.tr('guardian_name_error')
                : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: c.guardianRelation,
            label: context.tr('guardian_relation'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: c.guardianAadhaarNumber,
            label: '${context.tr('guardian_aadhaar')} *',
            keyboardType: TextInputType.number,
            validator: (v) => v?.trim().length == 12
                ? null
                : context.tr('candidate_aadhaar_error'),
          ),
          const SizedBox(height: 12),
          _photoCard(
            context,
            title: context.tr('aadhaar_document'),
            subtitle: '${context.tr('document_hint')} *',
            file: c.guardianAadhaar,
            onPick: () => c.pickDocument(false, ImageSource.gallery),
          ),
        ] else ...[
          const SizedBox(height: 16),
          Text(
            context.tr('remarriage_photo_note'),
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
        ],

        if (c.documentError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              context.tr(c.documentErrorKey ?? 'document_error'),
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),

        const SizedBox(height: 22),
        Text(
          context.tr('optional_photos'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        _photoCard(
          context,
          title: context.tr('passport_photo'),
          subtitle: c.isRemarriage
              ? context.tr('optional')
              : context.tr('passport_photo_detail'),
          file: c.passportPhoto,
          onPick: () => c.pickPhoto(true, ImageSource.gallery),
        ),
        const SizedBox(height: 10),
        _photoCard(
          context,
          title: context.tr('full_photo'),
          subtitle: c.isRemarriage
              ? context.tr('optional')
              : context.tr('full_photo_detail'),
          file: c.fullPhoto,
          onPick: () => c.pickPhoto(false, ImageSource.gallery),
        ),
      ],
    );
  }
}

// ── Progress Header ────────────────────────────────────────────
class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.step,
    required this.total,
    required this.title,
    required this.icon,
  });

  final int step;
  final int total;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (step + 1) / total;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: .08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: scheme.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${step + 1}/$total',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHigh,
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Bar ─────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: .96),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: .12),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: AppButton(label: label, onPressed: onPressed),
    );
  }
}
