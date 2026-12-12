/// Options that control the generated models and keyboard layout.
public struct DactylOptions: Sendable, Equatable {
    /// Only write `validate_00_test_keys.scad` with a few keys.
    public var writeTestKeys: Bool
    /// Add the key caps to the output for testing.
    public var addCaps: Bool
    /// The placement of the keys.
    public var layout: KeyboardLayout
    /// Write the `validate_*` files for intermediate geometry steps.
    public var createIntermediateArtifacts: Bool

    public init(
        writeTestKeys: Bool = false,
        addCaps: Bool = false,
        bowl: BowlLayout = .classic,
        thumbCluster: ThumbClusterLayout = .dactyl,
        createIntermediateArtifacts: Bool = true
    ) {
        self.init(
            layout: KeyboardLayout(bowl: bowl, thumbCluster: thumbCluster),
            writeTestKeys: writeTestKeys,
            addCaps: addCaps,
            createIntermediateArtifacts: createIntermediateArtifacts
        )
    }

    public init(
        layout: KeyboardLayout,
        writeTestKeys: Bool = false,
        addCaps: Bool = false,
        createIntermediateArtifacts: Bool = true
    ) {
        self.writeTestKeys = writeTestKeys
        self.addCaps = addCaps
        self.layout = layout
        self.createIntermediateArtifacts = createIntermediateArtifacts
    }

    public var bowl: BowlLayout {
        get { layout.bowl }
        set { layout.bowl = newValue }
    }

    /// The thumb cluster: `.dactyl`, `.manuform`, or one of `ThumbClusterLayout.presets`.
    public var thumbCluster: ThumbClusterLayout {
        get { layout.thumbCluster }
        set { layout.thumbCluster = newValue }
    }
}
