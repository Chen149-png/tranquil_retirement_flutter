import 'package:flutter/material.dart';

class FloatDropdownFilter extends StatefulWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;
  final Widget child;

  const FloatDropdownFilter({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.child,
  });

  @override
  State<FloatDropdownFilter> createState() => _FloatDropdownFilterState();
}

class _FloatDropdownFilterState extends State<FloatDropdownFilter> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isShow = false;
  double _buttonWidth = 0;

  void _closeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
      setState(() => _isShow = false);
    }
  }

  void _createOverlay() {
    _overlayEntry = OverlayEntry(builder: (context) {
      return Positioned(
        width: _buttonWidth,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 5),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: widget.items
                    .map((item) => ListTile(
                          title: Text(item),
                          selected: widget.selected == item,
                          onTap: () {
                            widget.onSelect(item);
                            _closeOverlay();
                          },
                        ))
                    .toList(),
              ),
            ),
          ),
        ),
      );
    });
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _toggleDropdown() {
    if (_isShow) {
      _closeOverlay();
    } else {
      final box = context.findRenderObject() as RenderBox;
      _buttonWidth = box.size.width;
      _createOverlay();
      setState(() => _isShow = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggleDropdown,
        child: widget.child,
      ),
    );
  }
}
