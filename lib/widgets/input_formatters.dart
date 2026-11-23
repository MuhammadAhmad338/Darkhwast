/// ID / passport numbers differ by country, so any mix of letters, digits,
/// spaces and dashes is accepted (for example 35202-1234567-1 or AB1234567).
final idPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9 \-/]{2,29}$');
/// Any international phone number: optional + then 7 to 15 digits.
final phonePattern = RegExp(r'^\+?\d{7,15}$');
