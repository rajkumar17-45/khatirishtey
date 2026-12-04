// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
//
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../../../core/models/location_master_data.dart';
// import '../../../core/business/matching_rules.dart';
// import '../domain/registration_controller.dart';
// import '../../../app/localization/localization_extension.dart';
//
// class RegistrationScreen extends StatelessWidget {
//   const RegistrationScreen({
//     super.key,
//     this.locationMasterData = LocationMasterData.empty,
//     this.ageConfiguration,
//     this.allowOfflineDemo = false,
//   });
//
//   final LocationMasterData locationMasterData;
//   final RegistrationAgeConfiguration? ageConfiguration;
//   final bool allowOfflineDemo;
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => RegistrationController(
//         locationMasterData: locationMasterData,
//         ageConfiguration: ageConfiguration,
//         allowOfflineDemo: allowOfflineDemo,
//       ),
//       child: const _RegistrationView(),
//     );
//   }
// }
//
// class _RegistrationView extends StatelessWidget {
//   const _RegistrationView();
//
//   static const _disabilities = [
//     'none',
//     'visual',
//     'hearing',
//     'mobility',
//     'speech',
//     'other',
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
//     final scheme = Theme.of(context).colorScheme;
//
//     final titles = [
//       context.tr('basic_info'),
//       context.tr('address_economic'),
//       c.isRemarriageOrNatara
//           ? context.tr('personal_details')
//           : context.tr('religion_gotra_birth'),
//       context.tr('physical_details'),
//       context.tr('verification_photos'),
//     ];
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(context.tr('registration_title')),
//         leading: c.step > 0
//             ? IconButton(
//                 onPressed: c.previous,
//                 icon: const Icon(Icons.arrow_back_rounded),
//               )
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
//                           begin: const Offset(0.04, 0),
//                           end: Offset.zero,
//                         ).animate(anim),
//                         child: child,
//                       ),
//                     ),
//                     child: KeyedSubtree(
//                       key: ValueKey('${c.step}_${c.maritalStatus}'),
//                       child: _buildStep(context, c),
//                     ),
//                   ),
//                 ),
//               ),
//               _BottomBar(
//                 label: c.step == 4
//                     ? context.tr('review_registration_setup')
//                     : context.tr('next'),
//                 onPressed: () {
//                   final submitted = c.next();
//                   if (submitted && c.birthDateError == null) {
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
//   // ── Helpers ──────────────────────────────────────────────────
//   Widget _sectionTitle(BuildContext context, String title, {IconData? icon}) {
//     final scheme = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16, top: 4),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: scheme.primaryContainer.withValues(alpha: 0.55),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               icon ?? Icons.label_outline,
//               size: 18,
//               color: scheme.onPrimaryContainer,
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               title,
//               style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _choiceSection(
//     BuildContext context, {
//     required String title,
//     required List<String> options,
//     required String? value,
//     required ValueChanged<String> onChanged,
//   }) {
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
//   Widget _datePickerTile(
//     BuildContext context, {
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Material(
//       color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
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
//               Icon(
//                 Icons.keyboard_arrow_down_rounded,
//                 color: scheme.onSurfaceVariant,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _photoCard(
//     BuildContext context, {
//     required String title,
//     required String subtitle,
//     required XFile? file,
//     required VoidCallback onPick,
//   }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Container(
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: (file != null ? scheme.primary : scheme.shadow).withValues(
//               alpha: file != null ? .12 : .06,
//             ),
//             blurRadius: 22,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: onPick,
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Row(
//             children: [
//               Container(
//                 width: 72,
//                 height: 72,
//                 decoration: BoxDecoration(
//                   color: scheme.surfaceContainer,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: file == null
//                     ? Icon(Icons.add_a_photo_outlined, color: scheme.primary)
//                     : ClipRRect(
//                         borderRadius: BorderRadius.circular(12),
//                         child: Image.file(File(file.path), fit: BoxFit.cover),
//                       ),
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
//               Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Step 0: Basic (common) ───────────────────────────────────
//   Widget _stepBasic(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(
//           context,
//           context.tr('basic_info'),
//           icon: Icons.person_outline_rounded,
//         ),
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
//         AppTextField(controller: c.religion, label: context.tr('religion')),
//         const SizedBox(height: 14),
//         AppTextField(controller: c.caste, label: context.tr('caste_community')),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.name,
//           label: '${context.tr('name')} *',
//           hint: context.tr('name'),
//           validator: (v) =>
//               v?.trim().isEmpty ?? true ? context.tr('name_error') : null,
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
//           controller: c.motherName,
//           label: '${context.tr('mother_name')} *',
//           validator: (v) => v?.trim().isEmpty ?? true
//               ? context.tr('mother_name_error')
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
//   // ── Step 1: Address ──────────────────────────────────────────
//   Widget _stepAddress(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(
//           context,
//           context.tr('address_economic'),
//           icon: Icons.home_outlined,
//         ),
//         AppTextField(
//           controller: c.address,
//           label: '${context.tr('address')} *',
//           maxLines: 2,
//           validator: (v) =>
//               v?.trim().isEmpty ?? true ? context.tr('address_error') : null,
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.villageTownColony,
//           decoration: InputDecoration(
//             labelText: context.tr('village_town_colony'),
//           ),
//           items: (c.locationMasterData.villagesByCity[c.city] ?? const [])
//               .map((v) => DropdownMenuItem(value: v, child: Text(v)))
//               .toList(),
//           onChanged: c.setVillageTownColony,
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.city,
//           decoration: InputDecoration(labelText: context.tr('city')),
//           items: (c.locationMasterData.citiesByDistrict[c.district] ?? const [])
//               .map((v) => DropdownMenuItem(value: v, child: Text(v)))
//               .toList(),
//           onChanged: c.setCity,
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.pinCode,
//           label: '${context.tr('pin_code')} *',
//           keyboardType: TextInputType.number,
//           validator: (v) =>
//               v?.trim().length == 6 ? null : context.tr('pin_error'),
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue: c.locationMasterData.states.contains(c.state)
//               ? c.state
//               : null,
//           decoration: InputDecoration(labelText: context.tr('state')),
//           items: c.locationMasterData.states
//               .map((v) => DropdownMenuItem(value: v, child: Text(v)))
//               .toList(),
//           onChanged: c.setState,
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue:
//               c.locationMasterData.districtsByState[c.state]?.contains(
//                     c.district,
//                   ) ==
//                   true
//               ? c.district
//               : null,
//           decoration: InputDecoration(labelText: context.tr('district')),
//           items: (c.locationMasterData.districtsByState[c.state] ?? const [])
//               .map((v) => DropdownMenuItem(value: v, child: Text(v)))
//               .toList(),
//           onChanged: c.setDistrict,
//         ),
//         const SizedBox(height: 14),
//         DropdownButtonFormField<String>(
//           initialValue:
//               c.locationMasterData.tehsilsByDistrict[c.district]?.contains(
//                     c.tehsil,
//                   ) ==
//                   true
//               ? c.tehsil
//               : null,
//           decoration: InputDecoration(labelText: context.tr('tehsil')),
//           items:
//               (c.locationMasterData.tehsilsByDistrict[c.district] ?? const [])
//                   .map((v) => DropdownMenuItem(value: v, child: Text(v)))
//                   .toList(),
//           onChanged: c.setTehsil,
//         ),
//         if (!c.locationMasterData.isConfigured)
//           Padding(
//             padding: const EdgeInsets.only(top: 8),
//             child: Text(
//               context.tr('location_data_unconfigured'),
//               style: TextStyle(color: Theme.of(context).colorScheme.error),
//             ),
//           ),
//         if (c.isEngagement) ...[
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: c.financialStatus,
//             label: '${context.tr('financial_status')} *',
//             hint: context.tr('financial_hint'),
//             maxLines: 3,
//             validator: (v) => v?.trim().isEmpty ?? true
//                 ? context.tr('financial_error')
//                 : null,
//           ),
//         ],
//       ],
//     );
//   }
//
//   // ── Step 2: Family / Personal ────────────────────────────────
//   Widget _stepFamily(BuildContext context, RegistrationController c) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(
//           context,
//           c.isRemarriageOrNatara
//               ? context.tr('personal_details')
//               : context.tr('religion_gotra_birth'),
//           icon: Icons.family_restroom_rounded,
//         ),
//         AppTextField(
//           controller: c.applicantGotra,
//           label: context.tr('applicant_gotra'),
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.fatherGotra,
//           label: context.tr('father_gotra'),
//         ),
//         const SizedBox(height: 14),
//         AppTextField(
//           controller: c.motherGotra,
//           label: context.tr('mother_gotra'),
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
//               initialDate: DateTime.now().subtract(
//                 const Duration(days: 365 * 25),
//               ),
//               firstDate: DateTime(1900),
//               lastDate: DateTime.now(),
//             );
//             if (date != null) c.setBirthDate(date);
//           },
//         ),
//         if (c.birthDateError != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 6, left: 4),
//             child: Text(
//               context.tr(c.birthDateErrorKey ?? 'adult_error'),
//               style: TextStyle(color: scheme.error, fontSize: 12),
//             ),
//           ),
//         const SizedBox(height: 14),
//
//         // Engagement only
//         if (c.isEngagement) ...[
//           AppTextField(
//             controller: c.birthPlace,
//             label: '${context.tr('birth_place')} *',
//             validator: (v) => v?.trim().isEmpty ?? true
//                 ? context.tr('birth_place_error')
//                 : null,
//           ),
//           const SizedBox(height: 14),
//           _datePickerTile(
//             context,
//             icon: Icons.access_time,
//             label: c.birthTime == null
//                 ? '${context.tr('birth_time')} *'
//                 : '${c.birthTime!.hour.toString().padLeft(2, '0')}:${c.birthTime!.minute.toString().padLeft(2, '0')}',
//             onTap: () async {
//               final time = await showTimePicker(
//                 context: context,
//                 initialTime:
//                     c.birthTime ?? const TimeOfDay(hour: 10, minute: 0),
//               );
//               if (time != null) c.setBirthTime(time);
//             },
//           ),
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: c.fatherOccupation,
//             label: context.tr('father_occupation'),
//           ),
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: c.motherOccupation,
//             label: context.tr('mother_occupation'),
//           ),
//         ],
//
//         // Remarriage/Natara only – Children
//         if (c.isRemarriageOrNatara) ...[
//           Text(
//             context.tr('children_count'),
//             style: const TextStyle(fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: AppTextField(
//                   controller: c.sons,
//                   label: context.tr('sons'),
//                   keyboardType: TextInputType.number,
//                   validator: (v) {
//                     if (v == null || v.trim().isEmpty) {
//                       return context.tr('required_mark');
//                     }
//                     return null;
//                   },
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: AppTextField(
//                   controller: c.daughters,
//                   label: context.tr('daughters'),
//                   keyboardType: TextInputType.number,
//                   validator: (v) {
//                     if (v == null || v.trim().isEmpty) {
//                       return context.tr('required_mark');
//                     }
//                     return null;
//                   },
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Text(
//             context.tr('children_hint'),
//             style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
//           ),
//           const SizedBox(height: 18),
//         ],
//
//         // Education (common)
//         AppTextField(
//           controller: c.education,
//           label: '${context.tr('education')} *',
//           hint: context.tr('education'),
//           validator: (v) =>
//               v?.trim().isEmpty ?? true ? context.tr('education_error') : null,
//         ),
//
//         // Occupation type chips – remarriage/Natara only
//         if (c.isRemarriageOrNatara) ...[
//           const SizedBox(height: 18),
//           Text(
//             context.tr('occupation_type'),
//             style: const TextStyle(fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 10),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: [
//               _occChip(context, c, 'govt', context.tr('govt_job')),
//               _occChip(context, c, 'private', context.tr('private_job')),
//               _occChip(context, c, 'business', context.tr('business')),
//               _occChip(context, c, 'agriculture', context.tr('agriculture')),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _occChip(
//     BuildContext context,
//     RegistrationController c,
//     String value,
//     String label,
//   ) {
//     final scheme = Theme.of(context).colorScheme;
//     final selected = c.occupationType == value;
//     return ChoiceChip(
//       label: Text(label),
//       selected: selected,
//       showCheckmark: false,
//       onSelected: (_) => c.setOccupationType(value),
//       selectedColor: scheme.primaryContainer,
//       side: BorderSide(
//         color: selected ? scheme.primary : scheme.outlineVariant,
//         width: selected ? 1.4 : 1,
//       ),
//       labelStyle: TextStyle(
//         color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
//         fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//       ),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
//     );
//   }
//
//   // ── Step 3: Physical ─────────────────────────────────────────
//   Widget _stepPhysical(BuildContext context, RegistrationController c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(
//           context,
//           context.tr('physical_details'),
//           icon: Icons.accessibility_new_rounded,
//         ),
//         Row(
//           children: [
//             Expanded(
//               child: DropdownButtonFormField<String>(
//                 initialValue: c.heightFeet,
//                 decoration: InputDecoration(
//                   labelText:
//                       '${context.tr('height')} - ${context.tr('feet')} *',
//                 ),
//                 items: List.generate(5, (i) => '${i + 3}')
//                     .map(
//                       (v) => DropdownMenuItem(value: v, child: Text('$v ft')),
//                     )
//                     .toList(),
//                 onChanged: c.setHeightFeet,
//                 validator: (v) =>
//                     v == null ? context.tr('required_mark') : null,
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
//                     .map(
//                       (v) => DropdownMenuItem(value: v, child: Text('$v in')),
//                     )
//                     .toList(),
//                 onChanged: c.setHeightInches,
//                 validator: (v) =>
//                     v == null ? context.tr('required_mark') : null,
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
//
//         // Disability + maternal details only for engagement
//         if (c.isEngagement) ...[
//           _choiceSection(
//             context,
//             title: context.tr('disability'),
//             options: _disabilities,
//             value: c.disabilityCategory,
//             onChanged: c.setDisabilityCategory,
//           ),
//           if (c.disabilityCategory != null &&
//               c.disabilityCategory != 'none') ...[
//             AppTextField(
//               controller: c.disabilityDetails,
//               label: '${context.tr('disability_details')} *',
//               maxLines: 3,
//               validator: (v) => v?.trim().isEmpty ?? true
//                   ? context.tr('disability_details_error')
//                   : null,
//             ),
//             const SizedBox(height: 14),
//           ],
//           AppTextField(
//             controller: c.maternalAddress,
//             label: context.tr('maternal_address'),
//           ),
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: c.maternalGrandfatherName,
//             label: context.tr('maternal_grandfather'),
//           ),
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: c.maternalUncleName,
//             label: context.tr('maternal_uncle'),
//           ),
//         ],
//       ],
//     );
//   }
//
//   // ── Step 4: Verification ─────────────────────────────────────
//   Widget _stepVerification(BuildContext context, RegistrationController c) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle(
//           context,
//           context.tr('verification_photos'),
//           icon: Icons.verified_user_outlined,
//         ),
//         Container(
//           padding: const EdgeInsets.all(18),
//           decoration: BoxDecoration(
//             color: scheme.errorContainer.withValues(alpha: .24),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: scheme.outlineVariant),
//           ),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(Icons.lock_outline_rounded, color: scheme.primary),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   context.tr('aadhaar_collection_unavailable'),
//                   style: TextStyle(color: scheme.onSurface, height: 1.45),
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         const SizedBox(height: 22),
//         Text(
//           context.tr('optional_photos'),
//           style: const TextStyle(fontWeight: FontWeight.w800),
//         ),
//         const SizedBox(height: 10),
//         _photoCard(
//           context,
//           title: context.tr('passport_photo'),
//           subtitle: c.isRemarriageOrNatara
//               ? context.tr('optional')
//               : context.tr('passport_photo_detail'),
//           file: c.passportPhoto,
//           onPick: () => c.pickPhoto(true, ImageSource.gallery),
//         ),
//         const SizedBox(height: 10),
//         _photoCard(
//           context,
//           title: context.tr('full_photo'),
//           subtitle: c.isRemarriageOrNatara
//               ? context.tr('optional')
//               : context.tr('full_photo_detail'),
//           file: c.fullPhoto,
//           onPick: () => c.pickPhoto(false, ImageSource.gallery),
//         ),
//       ],
//     );
//   }
// }
//
// // ── Progress Header ────────────────────────────────────────────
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
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.primary.withValues(alpha: .08),
//             blurRadius: 24,
//             offset: const Offset(0, 10),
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
//                   color: scheme.primaryContainer,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(icon, color: scheme.primary, size: 20),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     color: scheme.onSurface,
//                     fontWeight: FontWeight.w800,
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: scheme.surfaceContainerHigh,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   '${step + 1}/$total',
//                   style: TextStyle(
//                     color: scheme.onSurfaceVariant,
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
//               builder: (_, value, _) => LinearProgressIndicator(
//                 value: value,
//                 minHeight: 8,
//                 backgroundColor: scheme.surfaceContainerHigh,
//                 color: scheme.primary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Bottom Bar ─────────────────────────────────────────────────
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
//         color: scheme.surface.withValues(alpha: .96),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.shadow.withValues(alpha: .12),
//             blurRadius: 24,
//             offset: const Offset(0, -8),
//           ),
//         ],
//       ),
//       child: AppButton(label: label, onPressed: onPressed),
//     );
//   }
// }
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/business/matching_rules.dart';
import '../../../core/models/location_master_data.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/registration_controller.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({
    super.key,
    this.locationMasterData = LocationMasterData.empty,
    this.ageConfiguration,
    this.allowOfflineDemo = false,
  });

  final LocationMasterData locationMasterData;
  final RegistrationAgeConfiguration? ageConfiguration;
  final bool allowOfflineDemo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegistrationController(
        locationMasterData: locationMasterData,
        ageConfiguration: ageConfiguration,
        allowOfflineDemo: allowOfflineDemo,
      ),
      child: const _RegistrationView(),
    );
  }
}

class _RegistrationView extends StatelessWidget {
  const _RegistrationView();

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final titles = [
      context.tr('basic_info'),
      context.tr('address_economic'),
      c.isRemarriageOrNatara
          ? context.tr('personal_details')
          : context.tr('religion_gotra_birth'),
      context.tr('physical_details'),
      context.tr('verification_photos'),
    ];

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: c.step > 0
            ? IconButton(
          onPressed: () {
            HapticFeedback.selectionClick();
            c.previous();
          },
          icon: const Icon(Icons.arrow_back_rounded),
        )
            : IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(
          context.tr('registration_title'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${c.step + 1} / 5',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: c.formKey,
          child: Column(
            children: [
              // ── 1. Interactive 5-Step Node Track ───────────────────
              _StepNodeHeader(
                step: c.step,
                titles: titles,
                icons: _stepIcons,
                onTapPreviousStep: (target) {
                  if (target < c.step) {
                    HapticFeedback.selectionClick();
                    while (c.step > target) {
                      c.previous();
                    }
                  }
                },
              ),

              // ── 2. Animated Form Canvas ──────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.035, 0),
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

              // ── 3. Frosted Bottom Action Bar ─────────────────────
              _FrostedBottomBar(
                step: c.step,
                label: c.step == 4
                    ? context.tr('review_registration_setup')
                    : context.tr('next'),
                onBack: c.step > 0
                    ? () {
                  HapticFeedback.selectionClick();
                  c.previous();
                }
                    : null,
                onNext: () {
                  HapticFeedback.mediumImpact();
                  final submitted = c.next();
                  if (submitted && c.birthDateError == null) {
                    context.push('/category');
                  }
                  if (!submitted && c.stepErrorKey != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr(c.stepErrorKey!)),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: colors.error,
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

  // ── Choice Helpers ───────────────────────────────────────────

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

  Widget _binaryTileSelector(
      BuildContext context, {
        required String title,
        required List<(String, IconData)> options,
        required String? value,
        required ValueChanged<String> onChanged,
      }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: options.asMap().entries.map((entry) {
            final idx = entry.key;
            final opt = entry.value;
            final key = opt.$1;
            final icon = opt.$2;
            final selected = value == key;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(key);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  margin: EdgeInsets.only(right: idx < options.length - 1 ? 10 : 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.primaryContainer
                        : colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.65),
                      width: selected ? 1.6 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 19,
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _localizedChoice(context, key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: selected
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: colors.primary,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _pillWrapSelector(
      BuildContext context, {
        required String title,
        required List<String> options,
        required String? value,
        required ValueChanged<String> onChanged,
      }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final selected = value == option;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(option);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected
                        ? colors.primary
                        : colors.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
                child: Text(
                  _localizedChoice(context, option),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _datePickerTile(
      BuildContext context, {
        required IconData icon,
        required String label,
        required bool hasValue,
        required VoidCallback onTap,
      }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: hasValue
          ? colors.primaryContainer.withValues(alpha: 0.45)
          : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasValue
                  ? colors.primary.withValues(alpha: 0.45)
                  : colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                    color: hasValue
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: colors.onSurfaceVariant,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final uploaded = file != null;

    return Container(
      decoration: BoxDecoration(
        color: uploaded
            ? colors.primaryContainer.withValues(alpha: 0.3)
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: uploaded
              ? colors.primary.withValues(alpha: 0.5)
              : colors.outlineVariant.withValues(alpha: 0.65),
          width: uploaded ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          HapticFeedback.selectionClick();
          onPick();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: file == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      color: colors.primary,
                      size: 24,
                    ),
                  ],
                )
                    : Image.file(File(file.path), fit: BoxFit.cover),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (uploaded)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: colors.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Step 0: Basic Info ───────────────────────────────────────
  Widget _stepBasic(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormGroupCard(
          eyebrow: context.tr('basic_info'),
          children: [
            _binaryTileSelector(
              context,
              title: '${context.tr('marital_status')} *',
              options: const [
                ('engagement', Icons.favorite_outline_rounded),
                ('remarriage', Icons.handshake_outlined),
              ],
              value: c.maritalStatus,
              onChanged: c.setMaritalStatus,
            ),
            _binaryTileSelector(
              context,
              title: '${context.tr('gender')} *',
              options: const [
                ('boy', Icons.male_rounded),
                ('girl', Icons.female_rounded),
              ],
              value: c.gender,
              onChanged: c.setGender,
            ),
            _binaryTileSelector(
              context,
              title: context.tr('manglik'),
              options: const [
                ('yes', Icons.auto_awesome_rounded),
                ('no', Icons.check_circle_outline_rounded),
              ],
              value: c.manglik,
              onChanged: c.setManglik,
            ),
            AppTextField(
              controller: c.religion,
              label: context.tr('religion'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: c.caste,
              label: context.tr('caste_community'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _FormGroupCard(
          eyebrow: context.tr('family_details'),
          children: [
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
              controller: c.motherName,
              label: '${context.tr('mother_name')} *',
              validator: (v) => v?.trim().isEmpty ?? true
                  ? context.tr('mother_name_error')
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
                return v.trim().length == 10
                    ? null
                    : context.tr('mobile_error');
              },
            ),
          ],
        ),
      ],
    );
  }

  // ── Step 1: Address & Economic ───────────────────────────────
  Widget _stepAddress(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormGroupCard(
          eyebrow: context.tr('address_economic'),
          children: [
            AppTextField(
              controller: c.address,
              label: '${context.tr('address')} *',
              maxLines: 2,
              validator: (v) => v?.trim().isEmpty ?? true
                  ? context.tr('address_error')
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: c.locationMasterData.states.contains(c.state)
                  ? c.state
                  : null,
              decoration: InputDecoration(labelText: context.tr('state')),
              items: c.locationMasterData.states
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: c.setState,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value:
              c.locationMasterData.districtsByState[c.state]?.contains(
                c.district,
              ) ==
                  true
                  ? c.district
                  : null,
              decoration: InputDecoration(labelText: context.tr('district')),
              items:
              (c.locationMasterData.districtsByState[c.state] ?? const [])
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: c.setDistrict,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value:
              c.locationMasterData.tehsilsByDistrict[c.district]?.contains(
                c.tehsil,
              ) ==
                  true
                  ? c.tehsil
                  : null,
              decoration: InputDecoration(labelText: context.tr('tehsil')),
              items:
              (c.locationMasterData.tehsilsByDistrict[c.district] ??
                  const [])
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: c.setTehsil,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: c.city,
              decoration: InputDecoration(labelText: context.tr('city')),
              items:
              (c.locationMasterData.citiesByDistrict[c.district] ??
                  const [])
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: c.setCity,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: c.villageTownColony,
              decoration: InputDecoration(
                labelText: context.tr('village_town_colony'),
              ),
              items:
              (c.locationMasterData.villagesByCity[c.city] ?? const [])
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: c.setVillageTownColony,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: c.pinCode,
              label: '${context.tr('pin_code')} *',
              keyboardType: TextInputType.number,
              validator: (v) =>
              v?.trim().length == 6 ? null : context.tr('pin_error'),
            ),
            if (!c.locationMasterData.isConfigured)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  context.tr('location_data_unconfigured'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        if (c.isEngagement) ...[
          const SizedBox(height: 16),
          _FormGroupCard(
            eyebrow: context.tr('financial_status'),
            children: [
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
          ),
        ],
      ],
    );
  }

  // ── Step 2: Family / Gotra / Birth ───────────────────────────
  Widget _stepFamily(BuildContext context, RegistrationController c) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormGroupCard(
          eyebrow: c.isRemarriageOrNatara
              ? context.tr('personal_details')
              : context.tr('religion_gotra_birth'),
          children: [
            AppTextField(
              controller: c.applicantGotra,
              label: context.tr('applicant_gotra'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: c.fatherGotra,
              label: context.tr('father_gotra'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: c.motherGotra,
              label: context.tr('mother_gotra'),
            ),
            const SizedBox(height: 16),
            _datePickerTile(
              context,
              icon: Icons.calendar_month_outlined,
              hasValue: c.birthDate != null,
              label: c.birthDate == null
                  ? '${context.tr('birth_date')} * (DD/MM/YYYY)'
                  : DateFormat('dd/MM/yyyy').format(c.birthDate!),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().subtract(
                    const Duration(days: 365 * 25),
                  ),
                  firstDate: DateTime(1900),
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
                  style: TextStyle(color: colors.error, fontSize: 12),
                ),
              ),
            if (c.isEngagement) ...[
              const SizedBox(height: 14),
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
                icon: Icons.access_time_rounded,
                hasValue: c.birthTime != null,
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
            ],
          ],
        ),
        const SizedBox(height: 16),
        _FormGroupCard(
          eyebrow: context.tr('education_occupation'),
          children: [
            if (c.isEngagement) ...[
              AppTextField(
                controller: c.fatherOccupation,
                label: context.tr('father_occupation'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: c.motherOccupation,
                label: context.tr('mother_occupation'),
              ),
              const SizedBox(height: 14),
            ],
            if (c.isRemarriageOrNatara) ...[
              Text(
                context.tr('children_count'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: c.sons,
                      label: context.tr('sons'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? context.tr('required_mark')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: c.daughters,
                      label: context.tr('daughters'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? context.tr('required_mark')
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('children_hint'),
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
            ],
            AppTextField(
              controller: c.education,
              label: '${context.tr('education')} *',
              hint: context.tr('education'),
              validator: (v) => v?.trim().isEmpty ?? true
                  ? context.tr('education_error')
                  : null,
            ),
            if (c.isRemarriageOrNatara) ...[
              const SizedBox(height: 18),
              Text(
                context.tr('occupation_type'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _occChip(context, c, 'govt', context.tr('govt_job')),
                  _occChip(context, c, 'private', context.tr('private_job')),
                  _occChip(context, c, 'business', context.tr('business')),
                  _occChip(
                    context,
                    c,
                    'agriculture',
                    context.tr('agriculture'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _occChip(
      BuildContext context,
      RegistrationController c,
      String value,
      String label,
      ) {
    final colors = Theme.of(context).colorScheme;
    final selected = c.occupationType == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        c.setOccupationType(value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ── Step 3: Physical ─────────────────────────────────────────
  Widget _stepPhysical(BuildContext context, RegistrationController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormGroupCard(
          eyebrow: context.tr('physical_details'),
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: c.heightFeet,
                    decoration: InputDecoration(
                      labelText:
                      '${context.tr('height')} - ${context.tr('feet')} *',
                    ),
                    items: List.generate(5, (i) => '${i + 3}')
                        .map(
                          (v) =>
                          DropdownMenuItem(value: v, child: Text('$v ft')),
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
                    value: c.heightInches,
                    decoration: InputDecoration(
                      labelText: '${context.tr('inches')} *',
                    ),
                    items: List.generate(12, (i) => '$i')
                        .map(
                          (v) =>
                          DropdownMenuItem(value: v, child: Text('$v in')),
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
            const SizedBox(height: 18),
            _binaryTileSelector(
              context,
              title: context.tr('complexion'),
              options: const [
                ('wheatish', Icons.wb_sunny_outlined),
                ('fair', Icons.brightness_high_outlined),
              ],
              value: c.color,
              onChanged: c.setColor,
            ),
          ],
        ),
        if (c.isEngagement) ...[
          const SizedBox(height: 16),
          _FormGroupCard(
            eyebrow: context.tr('maternal_gotra'),
            children: [
              _pillWrapSelector(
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
          ),
        ],
      ],
    );
  }

  // ── Step 4: Verification & Photos ────────────────────────────
  Widget _stepVerification(BuildContext context, RegistrationController c) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.tertiaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.tertiary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.tertiary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: colors.tertiary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('aadhaar_collection_unavailable'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            context.tr('optional_photos').toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
        ),
        _photoCard(
          context,
          title: context.tr('passport_photo'),
          subtitle: c.isRemarriageOrNatara
              ? context.tr('optional')
              : context.tr('passport_photo_detail'),
          file: c.passportPhoto,
          onPick: () => c.pickPhoto(true, ImageSource.gallery),
        ),
        const SizedBox(height: 12),
        _photoCard(
          context,
          title: context.tr('full_photo'),
          subtitle: c.isRemarriageOrNatara
              ? context.tr('optional')
              : context.tr('full_photo_detail'),
          file: c.fullPhoto,
          onPick: () => c.pickPhoto(false, ImageSource.gallery),
        ),
      ],
    );
  }
}

/* ================================================================== */
/*  1. Interactive 5-Step Node Track Header                           */
/* ================================================================== */

class _StepNodeHeader extends StatelessWidget {
  const _StepNodeHeader({
    required this.step,
    required this.titles,
    required this.icons,
    required this.onTapPreviousStep,
  });

  final int step;
  final List<String> titles;
  final List<IconData> icons;
  final ValueChanged<int> onTapPreviousStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Connected Step Nodes
          Row(
            children: List.generate(titles.length * 2 - 1, (rawIdx) {
              if (rawIdx.isOdd) {
                final lineStep = rawIdx ~/ 2;
                final completed = lineStep < step;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 2.5,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: completed
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }

              final nodeIdx = rawIdx ~/ 2;
              final isCurrent = nodeIdx == step;
              final isDone = nodeIdx < step;

              return GestureDetector(
                onTap: isDone ? () => onTapPreviousStep(nodeIdx) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: isCurrent ? 40 : 32,
                  height: isCurrent ? 40 : 32,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? colors.primary
                        : isDone
                        ? colors.primaryContainer
                        : colors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCurrent || isDone
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.6),
                      width: isCurrent ? 1.8 : 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDone ? Icons.check_rounded : icons[nodeIdx],
                    size: isCurrent ? 19 : 15,
                    color: isCurrent
                        ? colors.onPrimary
                        : isDone
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 14),

          // Animated Step Chapter Title
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Text(
              titles[step],
              key: ValueKey(step),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  2. Grouped Editorial Form Card                                    */
/* ================================================================== */

class _FormGroupCard extends StatelessWidget {
  const _FormGroupCard({
    required this.eyebrow,
    required this.children,
  });

  final String eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  3. Frosted Bottom Navigation Bar                                  */
/* ================================================================== */

class _FrostedBottomBar extends StatelessWidget {
  const _FrostedBottomBar({
    required this.step,
    required this.label,
    this.onBack,
    required this.onNext,
  });

  final int step;
  final String label;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.9),
            border: Border(
              top: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Row(
            children: [
              if (onBack != null) ...[
                Material(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: colors.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: AppButton(label: label, onPressed: onNext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}