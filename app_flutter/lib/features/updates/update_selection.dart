import 'package:material_ui/material_ui.dart';

import '../../getter_adapter.dart';
import '../../shared/update_eligibility.dart';

enum SelectionMode {
  /// No checkboxes; rows show versions / task state.
  none,

  /// User entered selection mode (toolbar action / long-press); checkboxes
  /// are interactive.
  manual,

  /// Started by "Update all": included rows show a gray auto-checked box.
  updateAll,
}

/// Local (UI-side) lifecycle of a package update while getter has not yet
/// produced a runtime task snapshot for it.
enum LocalUpdatePhase { checking, queued, error }

/// Selection + per-package progress state of the Updates page.
class UpdateSelectionController extends ChangeNotifier {
  SelectionMode mode = SelectionMode.none;

  /// Manually checked package ids (manual mode).
  final Set<String> manual = <String>{};

  /// Packages included in the running "Update all".
  final Set<String> autoSelected = <String>{};

  final Map<String, LocalUpdatePhase> localPhase = <String, LocalUpdatePhase>{};
  final Map<String, String> localError = <String, String>{};

  bool get isSelecting => mode != SelectionMode.none;

  void enterManual({String? initial}) {
    mode = SelectionMode.manual;
    manual.clear();
    if (initial != null) manual.add(initial);
    notifyListeners();
  }

  void exit() {
    mode = SelectionMode.none;
    manual.clear();
    notifyListeners();
  }

  void toggle(String packageId) {
    if (mode != SelectionMode.manual) return;
    if (!manual.remove(packageId)) manual.add(packageId);
    notifyListeners();
  }

  void selectAllManual(Iterable<String> ids) {
    manual
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  /// The checkbox state of a row.
  ///
  /// * manual mode: checked iff user checked it;
  /// * update-all mode: checked (gray) iff in the auto-selected set.
  bool? checkboxValue(AppSummary app, UpdateEligibility eligibility) {
    switch (mode) {
      case SelectionMode.none:
        return null;
      case SelectionMode.manual:
        // Only selectable (updatable, not pinned) rows get a checkbox.
        return eligibility.selectable ? manual.contains(app.id) : null;
      case SelectionMode.updateAll:
        // Only rows included in the running batch show the gray auto-check.
        return autoSelected.contains(app.id) ? true : null;
    }
  }

  void beginUpdateAll(Iterable<String> ids) {
    mode = SelectionMode.updateAll;
    manual.clear();
    autoSelected
      ..clear()
      ..addAll(ids);
    for (final id in autoSelected) {
      localPhase[id] = LocalUpdatePhase.checking;
    }
    notifyListeners();
  }

  void beginManualUpdate(Iterable<String> ids) {
    final list = ids.toList();
    mode = SelectionMode.updateAll;
    manual.clear();
    autoSelected
      ..clear()
      ..addAll(list);
    for (final id in list) {
      localPhase[id] = LocalUpdatePhase.checking;
    }
    notifyListeners();
  }

  void setLocalPhase(String id, LocalUpdatePhase phase, {String? error}) {
    localPhase[id] = phase;
    if (error != null) localError[id] = error;
    notifyListeners();
  }

  void clearLocal(String id) {
    localPhase.remove(id);
    localError.remove(id);
    notifyListeners();
  }

  /// After all tasks finished, drop back to normal mode.
  void finishRun() {
    if (mode == SelectionMode.updateAll) {
      mode = SelectionMode.none;
      notifyListeners();
    }
  }
}
