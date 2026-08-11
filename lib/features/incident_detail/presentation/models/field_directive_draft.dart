enum FieldDirectiveType {
  evacuate,
  dispatch,
  isolate,
  requestTelemetry,
}

class FieldDirectiveDraft {
  const FieldDirectiveDraft({
    required this.type,
    required this.note,
  });

  final FieldDirectiveType type;
  final String note;
}
