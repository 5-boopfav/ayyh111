typedef EventCallback = void Function(WidgetEvent event);

class WidgetEvent {
  final Object type;
  final Object? sender;
  final dynamic data;

  const WidgetEvent({
    required this.type,
    this.sender,
    this.data,
  });
}
