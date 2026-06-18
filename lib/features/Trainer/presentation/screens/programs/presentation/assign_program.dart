import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/assign_program_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/assign_program_model.dart';

class AssignProgram extends StatefulWidget {
  final int? programId;
  final String programName;

  const AssignProgram({
    super.key,
    this.programId,
    this.programName = 'Holistic Habit Transformation',
  });

  @override
  State<AssignProgram> createState() => _AssignProgramState();
}

class _AssignProgramState extends State<AssignProgram> {
  late final AssignProgramController _controller;
  late final String _controllerTag;

  @override
  void initState() {
    super.initState();
    _controllerTag =
        'assign_program_${widget.programId ?? 0}_${identityHashCode(this)}';
    _controller = Get.put(
      AssignProgramController(
        programId: widget.programId,
        programName: widget.programName,
      ),
      tag: _controllerTag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<AssignProgramController>(tag: _controllerTag)) {
      Get.delete<AssignProgramController>(tag: _controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundMint,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new, size: 18.sp),
          color: AppColors.uiTitle,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.sp, 4.sp, 16.sp, 16.sp),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assign Program',
                  style: getTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    lineHeight: 24,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 4.sp),
                Text(
                  'Select Clients To Assign To ${widget.programName}',
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    lineHeight: 16,
                    color: AppColors.uiSubtitle,
                  ),
                ),
                if (_controller.hasSelection) ...[
                  SizedBox(height: 4.sp),
                  Text(
                    '${_controller.selectedUserIds.length} client(s) selected',
                    style: getTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      lineHeight: 14,
                      color: AppColors.primarybutton,
                    ),
                  ),
                ],
                SizedBox(height: 12.sp),
                _SearchField(
                  controller: _controller.searchController,
                  onChanged: _controller.updateSearch,
                ),
                SizedBox(height: 12.sp),
                Expanded(child: _buildClientList()),
                SizedBox(height: 16.sp),
                SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    text: _controller.isSubmitting.value
                        ? 'Assigning...'
                        : 'Assign Program',
                    onPressed:
                        !_controller.hasSelection || _controller.isSubmitting.value
                            ? () {}
                            : () async {
                                final bool isSuccess =
                                    await _controller.assignSelectedUsers();
                                if (isSuccess && mounted) {
                                  Get.back(result: true);
                                }
                              },
                    fillColor:
                        !_controller.hasSelection && !_controller.isSubmitting.value
                            ? AppColors.uiBorder
                            : AppColors.primarybutton,
                    textColor:
                        !_controller.hasSelection && !_controller.isSubmitting.value
                            ? AppColors.uiMuted
                            : Colors.white,
                    suffixIcon: null,
                    showShadow: _controller.hasSelection,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 10.sp),
                SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    text: 'Skip For Now',
                    onPressed: () => Get.back(),
                    fillColor: Colors.white,
                    textColor: AppColors.uiBody,
                    borderColor: AppColors.uiBorder,
                    suffixIcon: null,
                    fontSize: 14,
                    showShadow: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClientList() {
    if (_controller.isLoadingClients.value) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primarybutton),
        ),
      );
    }

    if (_controller.clientsError.value.isNotEmpty) {
      return _FeedbackState(
        title: _controller.clientsError.value,
        actionLabel: 'Retry',
        onAction: _controller.fetchClients,
      );
    }

    final List<AssignableClientModel> filtered = _controller.filteredClients;
    if (filtered.isEmpty) {
      return _FeedbackState(
        title: _controller.searchQuery.value.trim().isEmpty
            ? 'No clients found'
            : 'No clients matched your search',
        actionLabel: _controller.searchQuery.value.trim().isEmpty
            ? null
            : 'Clear Search',
        onAction: _controller.searchQuery.value.trim().isEmpty
            ? null
            : () {
                _controller.searchController.clear();
                _controller.updateSearch('');
              },
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 4.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: ListView.separated(
        itemCount: filtered.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: AppColors.uiBorder,
        ),
        itemBuilder: (context, index) {
          final AssignableClientModel client = filtered[index];
          return _ClientRow(
            client: client,
            selected: _controller.isSelected(client.id),
            onChanged: (bool? value) {
              _controller.toggleClientSelection(client.id, value ?? false);
            },
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.sp,
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.search, size: 16.sp, color: AppColors.uiMuted),
          SizedBox(width: 8.sp),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                isDense: true,
                hintText: 'Search Clients...',
                hintStyle: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiMuted,
                ),
                border: InputBorder.none,
              ),
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientRow extends StatelessWidget {
  final AssignableClientModel client;
  final bool selected;
  final ValueChanged<bool?> onChanged;

  const _ClientRow({
    required this.client,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.uiBody,
                  ),
                ),
                SizedBox(height: 4.sp),
                Text(
                  client.email.isEmpty ? 'No email available' : client.email,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: selected,
            onChanged: onChanged,
            activeColor: AppColors.primarybutton,
            checkColor: Colors.white,
            side: BorderSide(color: AppColors.uiBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackState extends StatelessWidget {
  const _FeedbackState({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiMuted,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: 8.sp),
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.primarybutton,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
