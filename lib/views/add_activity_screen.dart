
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../controllers/activity_controller.dart';

class AddActivityScreen extends StatefulWidget {
  final String? initialName;
  final String? initialCategory;
  final String? initialDescription;
  final Activity? activity;

  const AddActivityScreen({
    super.key,
    this.initialName,
    this.initialCategory,
    this.initialDescription,
    this.activity,
  });

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Entertainment';
  DateTime? _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      _nameController.text = widget.activity!.name;
      _descriptionController.text = widget.activity!.description;
      _selectedCategory = widget.activity!.category;
      _selectedDate = widget.activity!.date;
    } else {
      _nameController.text = widget.initialName ?? '';
      _descriptionController.text = widget.initialDescription ?? '';
      _selectedCategory = widget.initialCategory ?? 'Entertainment';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Select activity date
  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _selectedDate = selectedDate;
      });
    }
  }

  // Save or update activity in Firestore
  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an activity date.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to manage activities.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final activity = Activity(
      id: _isEditing ? widget.activity!.id : '',
      userId: user.uid,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      date: _selectedDate!,
      isCompleted: _isEditing ? widget.activity!.isCompleted : false,
    );

    bool success;

    if (_isEditing) {
      success = await context
          .read<ActivityController>()
          .updateActivity(activity);
    } else {
      success = await context
          .read<ActivityController>()
          .addActivity(activity);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Activity updated successfully!'
                : 'Activity added successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      if (_isEditing) {
        Navigator.pop(context, true);
      } else {
        _nameController.clear();
        _descriptionController.clear();

        setState(() {
          _selectedCategory = 'Entertainment';
          _selectedDate = null;
        });

        // Return to the previous screen when opened with a predefined activity.
        if (widget.initialName != null) {
          Navigator.pop(context);
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Failed to update activity. Please try again.'
                : 'Failed to add activity. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF247C91);
    const darkText = Color(0xFF183B4A);

    final bool showAppBar =
        widget.initialName != null || _isEditing;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF6FF),

      appBar: showAppBar
          ? AppBar(
              backgroundColor: const Color(0xFFEAF6FF),
              foregroundColor: darkText,
              elevation: 0,
              title: Text(
                _isEditing ? 'Edit Activity' : 'Add Activity',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing
                      ? 'Update Your Activity'
                      : 'Create a New Activity',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _isEditing
                      ? 'Make changes to your existing activity.'
                      : 'Plan something enjoyable or productive for your day.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF526D78),
                  ),
                ),

                const SizedBox(height: 24),

                // Activity name
                const Text(
                  'Activity Name',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration(
                    'Enter activity name',
                    Icons.event,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an activity name.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: _inputDecoration(
                    'Describe your activity',
                    Icons.description,
                  ).copyWith(
                    prefixIcon: Transform.translate(
                      offset: const Offset(0, -24),
                      child: const Icon(
                        Icons.description_outlined,
                        color: Color(0xFF247C91),
                        size: 20,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Category
                const Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: _inputDecoration(
                    'Select category',
                    Icons.category,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Entertainment',
                      child: Text('Entertainment'),
                    ),
                    DropdownMenuItem(
                      value: 'Lifestyle',
                      child: Text('Lifestyle'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 20),

                // Activity date
                const Text(
                  'Activity Date',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: _inputDecoration(
                      'Select activity date',
                      Icons.calendar_month,
                    ),
                    child: Text(
                      _selectedDate == null
                          ? 'Choose a date'
                          : '${_selectedDate!.day.toString().padLeft(2, '0')}/'
                              '${_selectedDate!.month.toString().padLeft(2, '0')}/'
                              '${_selectedDate!.year}',
                      style: TextStyle(
                        fontSize: 14,
                        color: _selectedDate == null
                            ? Colors.grey
                            : darkText,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Save or update button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveActivity,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            _isEditing
                                ? 'Update Activity'
                                : 'Save Activity',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Reusable input decoration
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF247C91),
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFD5E8EF),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF247C91),
          width: 1.5,
        ),
      ),
    );
  }
}
