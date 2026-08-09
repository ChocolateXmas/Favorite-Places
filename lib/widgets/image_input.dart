import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ImageInput extends StatefulWidget {
  const ImageInput({
    super.key,
    this.initialValue,
    this.validator,
    this.onSaved,
  });

  final File? initialValue;
  final FormFieldValidator<File>? validator;
  final FormFieldSetter<File>? onSaved;

  @override
  State<StatefulWidget> createState() {
    return _ImageInputState();
  }
}

class _ImageInputState extends State<ImageInput> {
  final _fieldKey = GlobalKey<FormFieldState<File>>();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null) {
      _selectedImage = widget.initialValue;
    }
  }

  void _imageInput() async {
    final imagePicker = ImagePicker();
    final pickedImage = await imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );
    if (pickedImage == null) return;
    final newImage = File(pickedImage.path);
    _fieldKey.currentState?.didChange(newImage);
    setState(() {
      _selectedImage = newImage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormField<File>(
      key: _fieldKey,
      initialValue: _selectedImage,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<File> fieldState) {
        final currentImage = fieldState.value ?? _selectedImage;
        Widget content = TextButton.icon(
          onPressed: _imageInput,
          icon: const Icon(Icons.camera),
          label: const Text('Take Picture'),
        );
        if (currentImage != null) {
          content = GestureDetector(
            onTap: _imageInput,
            child: Image.file(
              currentImage,
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          );
        }
        final hasError = fieldState.hasError;
        return Column(
          children: [
            Container(
              alignment: Alignment.center,
              height: 250,
              width: double.infinity,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withAlpha(180),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).primaryColor,
                  width: hasError ? 3.0 : 2.0,
                ),
              ),
              child: content,
            ),
            if (hasError && fieldState.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  fieldState.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12.0,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
