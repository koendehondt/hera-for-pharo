Class {
	#name : 'HeraScriptEditorTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-UI-Tests-Feature Browser',
	#package : 'Hera-UI-Tests',
	#tag : 'Feature Browser'
}

{ #category : 'helpers' }
HeraScriptEditorTestCase >> colorInTextAreaAt: anIndex [
	"Answer nil when the character has no color."

	^ (self textArea text attributesAt: anIndex)
		detect: [ :each | each isKindOf: TextColor ]
		ifFound: [ :each | each color ]
		ifNone: [ nil ]
]

{ #category : 'running' }
HeraScriptEditorTestCase >> describedClass [

	^ HeraScriptEditor
]

{ #category : 'helpers' }
HeraScriptEditorTestCase >> highlightedTextFor: aStepMethod in: aFeatureSelector [

	| scriptString |
	subject model: (HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestExamplesForTesting;
		featureMethodSelector: aFeatureSelector).
	subject build.
	subject setupAfterOpening.
	scriptString := subject text asString.
	^ (subject rangesOfStepsDefinedBy: aStepMethod) collect: [ :range |
		scriptString copyFrom: range first to: range last ] as: Array
]

{ #category : 'helpers' }
HeraScriptEditorTestCase >> openOnSigningInFeature [

	subject model: (HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestWithPassForTesting;
		featureMethodSelector: #signingInFeature).
	subject build.
	subject setupAfterOpening
]

{ #category : 'helpers' }
HeraScriptEditorTestCase >> pixelsOf: aForm [
	"Use a copy, because unhibernating changes the form."

	| copy |
	copy := aForm deepCopy.
	copy unhibernate.
	^ copy bits
]

{ #category : 'helpers' }
HeraScriptEditorTestCase >> selectionIntervalInTextArea [

	^ self textArea selectionInterval
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testButtonEnablementAfterTextChange [

	| featureMethodItem |
	subject setupAfterOpening.
	featureMethodItem := HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestWithPassForTesting;
		featureMethodSelector: #signingInFeature.
	subject model: featureMethodItem.
	subject text: 'Changed text'.
	self assert: subject isSaveButtonEnabled.
	self assert: subject isCancelButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testButtonEnablementForModel [

	| featureMethodItem |
	subject setupAfterOpening.
	subject model: nil.
	featureMethodItem := HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestWithPassForTesting;
		featureMethodSelector: #signingInFeature.
	subject model: featureMethodItem.
	self deny: subject isSaveButtonEnabled.
	self deny: subject isCancelButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testColorsWhileTyping [

	| originalScript position |
	self openOnSigningInFeature.
	originalScript := subject text asString.
	position := originalScript indexOfSubCollection: 'When I enter my'.
	self assert: (self colorInTextAreaAt: position) equals: Hera settings syntaxTheme stepKeywordColor.
	self textArea replaceFrom: position to: position with: '# ' asText.
	self assert: self textArea text asString equals: (originalScript copyReplaceAll: 'When I enter my' with: '# When I enter my').
	self assert: (self colorInTextAreaAt: position + 2) equals: Hera settings syntaxTheme commentColor.
	self assert: subject isSaveButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testHighlightedStepsInScenarioOutline [

	self
		assert: (self highlightedTextFor: HeraAcceptanceTestExamplesForTesting >> #stepIBuy:fruit: in: #featureWithScenarioOutline)
		equals: { 'When I buy <additional> "<fruit>"' }
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testHighlightedStepsWithArgument [
	"The argument of the step is not highlighted."

	| stepMethod |
	stepMethod := HeraAcceptanceTestExamplesForTesting new methodForStepDescription: 'I receive a ticket:'.
	self
		assert: (self highlightedTextFor: stepMethod in: #featureWithScenarioOutline)
		equals: { 'And I receive a ticket:' }
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testIconForKeepsOriginalIcon [
	"Icons are hibernated when an image is saved, so they can be hibernated or not when this test runs. Compare pixels, not the stored bits."

	| original originalPixels tinted issue |
	issue := HeraLintMissingStepDefinitionWarning new.
	original := subject iconNamed: issue iconName.
	original hibernate.
	originalPixels := self pixelsOf: original.
	tinted := subject iconFor: issue.
	self assert: tinted extent equals: original extent.
	self assert: (self pixelsOf: original) equals: originalPixels.
	Hera settings syntaxLightThemeDuring: [
		self assert: (subject iconFor: issue) identicalTo: original ]
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testInitialButtonEnablement [

	subject setupAfterOpening.
	self deny: subject isSaveButtonEnabled.
	self deny: subject isCancelButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testScriptMenuGroup [

	| rootGroup actions |
	rootGroup := SpActionGroup new beRoot.
	subject addScriptMenuGroupTo: rootGroup.
	self assert: rootGroup entries size equals: 1.
	actions := rootGroup entries first entries.
	self assert: (actions collect: [ :each | each name ]) asArray equals: #('References' 'Toggle line comment').
	self assert: (actions collect: [ :each | each shortcutKey ]) asArray equals: { $n meta . $/ meta }
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testThemeChangedKeepsScript [

	| featureMethodItem |
	subject setupAfterOpening.
	subject model: nil.
	featureMethodItem := HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestWithPassForTesting;
		featureMethodSelector: #signingInFeature.
	subject model: featureMethodItem.
	Hera settings syntaxLightThemeDuring: [
		subject themeChanged.
		self assertText: subject text equals: featureMethodItem richScript ].
	self deny: subject isSaveButtonEnabled.
	self deny: subject isCancelButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testThemeChangedWithoutModel [

	subject setupAfterOpening.
	subject themeChanged.
	self assert: subject text isEmpty.
	self deny: subject isSaveButtonEnabled.
	self deny: subject isCancelButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testToggleLineComment [

	| originalScript position |
	self openOnSigningInFeature.
	originalScript := subject text asString.
	position := originalScript indexOfSubCollection: 'When I enter my'.
	subject selectionInterval: (position to: position - 1).
	subject toggleLineComment.
	self assert: subject text asString equals: (originalScript copyReplaceAll: 'When I enter my' with: '# When I enter my').
	self assert: subject isSaveButtonEnabled.
	subject toggleLineComment.
	self assert: subject text asString equals: originalScript.
	self deny: subject isSaveButtonEnabled
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testToggleLineCommentCanBeUndone [

	| originalScript position |
	self openOnSigningInFeature.
	originalScript := subject text asString.
	position := originalScript indexOfSubCollection: 'When I enter my'.
	subject selectionInterval: (position to: position - 1).
	subject toggleLineComment.
	self deny: subject text asString equals: originalScript.
	subject undoLastEdit.
	self assert: subject text asString equals: originalScript
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testToggleLineCommentKeepsCaretAtEndOfLine [

	| line position |
	self openOnSigningInFeature.
	line := 'When I enter my credentials'.
	position := (subject text asString indexOfSubCollection: line) + line size.
	subject selectionInterval: (position to: position - 1).
	subject toggleLineComment.
	self assert: self selectionIntervalInTextArea equals: (position + 2 to: position + 1).
	subject toggleLineComment.
	self assert: self selectionIntervalInTextArea equals: (position to: position - 1)
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testToggleLineCommentKeepsSelection [

	| script start stop |
	self openOnSigningInFeature.
	script := subject text asString.
	start := script indexOfSubCollection: 'enter my'.
	stop := (script indexOfSubCollection: 'press the' startingAt: start) + 4.
	subject selectionInterval: (start to: stop).
	2 timesRepeat: [ subject toggleLineComment ].
	self assert: subject text asString equals: script.
	self assert: self selectionIntervalInTextArea equals: (start to: stop)
]

{ #category : 'tests' }
HeraScriptEditorTestCase >> testToggleLineCommentWithoutModel [

	subject build.
	subject setupAfterOpening.
	subject toggleLineComment.
	self assert: subject text isEmpty
]

{ #category : 'helpers' }
HeraScriptEditorTestCase >> textArea [

	| scriptPresenter |
	scriptPresenter := subject heraPresenterAt: 'Script' ifAbsent: [ self fail: 'The Script presenter is not found' ].
	^ scriptPresenter adapter widget textArea
]
