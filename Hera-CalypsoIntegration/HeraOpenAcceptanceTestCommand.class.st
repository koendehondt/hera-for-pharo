"
Open the selected acceptance test class in the Hera Feature Browser.
"
Class {
	#name : 'HeraOpenAcceptanceTestCommand',
	#superclass : 'HeraCalypsoCommand',
	#category : 'Hera-CalypsoIntegration',
	#package : 'Hera-CalypsoIntegration'
}

{ #category : 'testing' }
HeraOpenAcceptanceTestCommand class >> canBeExecutedInContext: aBrowserContext [

    ^ aBrowserContext lastSelectedClass
        ifNil: [ false ]
        ifNotNil: [ :cls | cls inheritsFrom: HeraAcceptanceTest ]
]

{ #category : 'activation' }
HeraOpenAcceptanceTestCommand class >> fullBrowserMenuActivation [

    <classAnnotation>

    ^ self contextMenuActivationClass
        byItemOf: ClyQueryMenuGroup
        order: 2000
        for: ClyFullBrowserClassContext
]

{ #category : 'activation' }
HeraOpenAcceptanceTestCommand class >> fullBrowserShortcutActivation [

    <classAnnotation>

    ^ self shortcutActivationClass
        by: (KMKeyCombinationSequence first: $o meta next: $h meta)
        for: ClyFullBrowserClassContext
]

{ #category : 'execution' }
HeraOpenAcceptanceTestCommand >> openFeatureBrowser [

    | scope featureBrowser |
    scope := HeraScope new addClass: selectedClass.
    featureBrowser := HeraApplication new openFeatureBrowserOnScope: scope.
    featureBrowser selectAcceptanceTestClassNamed: selectedClass nameInBrowser
]

{ #category : 'execution' }
HeraOpenAcceptanceTestCommand >> readSelectionFrom: aBrowserContext [

    selectedClass := aBrowserContext lastSelectedClass
]
