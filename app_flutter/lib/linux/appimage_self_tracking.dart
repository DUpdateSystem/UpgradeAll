/// Linux AppImage self-tracking.
///
/// The built-in self package is the unified cross-platform UpgradeAll rule
/// shared by every desktop platform; see `shared/self_tracking.dart`.
library;

export '../shared/self_tracking.dart'
    show
        applySelfTrackingToSnapshot,
        ensureSelfTrackingPackage,
        selfTrackingMetadata,
        selfTrackingPackageId,
        selfTrackingScript;
