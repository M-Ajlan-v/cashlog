String? validateCategory(String? value) {
  if (value == null || value.isEmpty) {
    return 'Please select a category';
  }
  return null;
}